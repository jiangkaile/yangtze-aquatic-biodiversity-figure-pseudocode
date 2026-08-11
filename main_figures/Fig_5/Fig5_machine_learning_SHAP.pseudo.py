"""NON-EXECUTABLE PSEUDOCODE: Fig. 5 machine learning and SHAP plots."""

CONFIG = {
    "phytoplankton": {
        "algorithm": "gradient_boosting_regressor",
        "hyperparameters": {
            "n_estimators": 218, "max_depth": 2, "learning_rate": 0.01,
            "subsample": 1.0, "min_samples_split": 13,
            "min_samples_leaf": 4, "max_features": "log2",
            "random_state": 42,
        },
    },
    "zooplankton": {
        "algorithm": "standardized_RBF_SVR",
        "hyperparameters": {
            "C": 0.45376675288647816,
            "gamma": 0.6733259097340946,
            "kernel": "rbf",
        },
    },
    "macrozoobenthos": {
        "algorithm": "gradient_boosting_regressor",
        "hyperparameters": {
            "n_estimators": 634, "max_depth": 7,
            "learning_rate": 0.11635148565339824,
            "subsample": 0.9812480457576551,
            "min_samples_split": 8, "min_samples_leaf": 6,
            "max_features": "log2", "random_state": 42,
        },
    },
}


def load_taxon_data(taxon):
    features = read_feature_names_from_taxon_correlation_matrix(taxon)
    response = read_taxon_response(taxon)
    predictors = concatenate_taxon_predictor_sheets(taxon)
    predictors = predictors[features]

    data = drop_rows_with_missing_response(response, predictors)
    # Faithful to the identified source workflow, predictor medians were
    # calculated before the 80/20 split. See VALIDATION_NOTES.md: an executable
    # reimplementation should verify that imputation was unnecessary or fit
    # imputation within each training split/fold to avoid preprocessing leakage.
    data.predictors = median_impute_each_predictor(data.predictors)
    return data.response, data.predictors, features


def fit_and_explain_taxon(taxon):
    y, X, features = load_taxon_data(taxon)
    X_train, X_test, y_train, y_test = random_train_test_split(
        X, y, test_fraction=0.20, random_seed=42
    )

    model = instantiate(CONFIG[taxon])
    model.fit(X_train, y_train)

    # Diagnostic predictions retained by the source workflow.
    calculate_metrics(model, X_train, y_train, label="train")
    calculate_metrics(model, X_test, y_test, label="test")
    calculate_five_fold_out_of_fold_metrics(
        model_spec=CONFIG[taxon], X=X, y=y,
        shuffle=True, random_seed=42
    )

    if CONFIG[taxon]["algorithm"] == "gradient_boosting_regressor":
        explainer = TreeSHAP(model)
        shap_values = explainer.explain(X, check_additivity=False)
    else:
        background = random_sample(X_train, maximum_rows=60, random_seed=42)
        explainer = KernelSHAP(model.predict, background)
        shap_values = explainer.explain(X, nsamples=200)

    mean_absolute_shap = mean(abs(shap_values), axis="rows")
    computed_order = rank_descending(mean_absolute_shap).first(15)

    # Use the final validated feature order stored with the manuscript analysis.
    # A fresh approximate KernelSHAP calculation for the SVR can slightly reorder
    # or exchange low-importance boundary features and must not silently replace
    # the validated display. Record differences as a sensitivity diagnostic.
    display_order = read_final_validated_feature_order(taxon)
    assert_all_features_exist_in_predictor_matrix(display_order, features)
    compare_and_log_rank_difference(display_order, computed_order)

    return {
        "X": X,
        "shap_values": shap_values,
        "mean_absolute_shap": mean_absolute_shap,
        "computed_order": computed_order,
        "display_order": display_order,
    }


def draw_taxon_panel(result, panel_letter):
    # Bar width represents global importance; points show sample-level SHAP
    # contributions and are colored by the original feature value.
    draw_horizontal_mean_absolute_SHAP_bars(
        order=result.display_order,
        widths=result.mean_absolute_shap[result.display_order],
    )
    overlay_SHAP_beeswarm(
        values=result.shap_values[result.display_order],
        feature_values=result.X[result.display_order],
        color_scale="low_blue_to_high_red",
    )
    draw_vertical_reference_line(x=0)
    label_x_axis("SHAP value (impact on model output)")
    label_panel(panel_letter)


phyto = fit_and_explain_taxon("phytoplankton")
zoo = fit_and_explain_taxon("zooplankton")
benthos = fit_and_explain_taxon("macrozoobenthos")

draw_taxon_panel(phyto, "a")
draw_taxon_panel(zoo, "b")
draw_taxon_panel(benthos, "c")
arrange_panels_horizontally(shared_feature_value_colorbar=True)
export_tiff(dpi=600, compression="LZW", background="white")
