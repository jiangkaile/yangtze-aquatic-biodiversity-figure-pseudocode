"""NON-EXECUTABLE PSEUDOCODE: Fig. S18 PET robustness analysis."""

SEED = 20260726
N_FOLDS = 5
N_REPEATS = 5
N_PERMUTATIONS = 30
CLIMATE = ["air_temperature", "PET", "precipitation"]
ANTHROPOGENIC = [
    "cropland", "forestland", "shrub", "grassland", "water_landcover",
    "barren_land", "impervious_surface", "human_activity_index",
]


def compute_vif(X):
    climate_z = standardize(X[CLIMATE])
    for variable in CLIMATE:
        r2 = OLS(
            response=climate_z[variable],
            predictors=climate_z[CLIMATE excluding variable],
        ).r_squared
        report(variable, VIF=1/(1-r2), tolerance=1-r2)


def orthogonalize_pet_in_fold(X, train, test):
    train_predictors = add_intercept(
        X.loc[train, ["air_temperature", "precipitation"]]
    )
    test_predictors = add_intercept(
        X.loc[test, ["air_temperature", "precipitation"]]
    )
    residualizer = OLS(
        response=X.loc[train, "PET"],
        predictors=train_predictors,
    ).fit()
    pet_train_residual = X.loc[train, "PET"] - residualizer.predict(train_predictors)
    pet_test_residual = X.loc[test, "PET"] - residualizer.predict(test_predictors)
    return replace_PET_with_residual(X, train, test, pet_train_residual, pet_test_residual)


partitions = materialize_partitions(repeated_k_fold(
    n_samples=117, n_folds=N_FOLDS, n_repeats=N_REPEATS,
    shuffle=True, random_seed=SEED
))

for taxon in ["Phytoplankton", "Zooplankton", "Macrozoobenthos"]:
    # Use the same 117 complete sites and taxon-specific predictor/response
    # matrices as the primary model analysis; do not select a new sample here.
    y_taxon, X_taxon = load_same_117_complete_cases(taxon)
    assert_row_order_matches_partitions(X_taxon, partitions)

    # VIFs describe the regional climate predictor set in the full model.
    compute_vif(X_taxon)

    # Reuse the selected algorithm and fixed tuned hyperparameters. No sensitivity
    # variant is re-tuned, but a fresh model is fitted within every training fold.
    model_spec = original_selected_algorithm_and_fixed_tuned_hyperparameters(taxon)

    for repeat, fold, train, test in partitions:
        variants = {
            "Full model": X_taxon,
            "Without PET": X_taxon.drop_column("PET"),
            "Orthogonalized PET": orthogonalize_pet_in_fold(
                X_taxon, train, test
            ),
        }

        for variant, X_variant in variants.items():
            model = instantiate_fresh_model(model_spec)
            model.fit(X_variant[train], y_taxon[train])
            prediction = model.predict(X_variant[test])
            save_out_of_fold_predictions(taxon, repeat, fold, variant, prediction)

            baseline_mse = MSE(y_taxon[test], prediction)
            blocks = {
                "Climate block": climate_columns_for(variant),
                "Measured anthropogenic block": ANTHROPOGENIC,
            }
            for block, columns in blocks.items():
                for permutation in range(N_PERMUTATIONS):
                    X_permuted = jointly_permute_rows(
                        X_variant[test], columns,
                        deterministic_seed(
                            SEED, taxon, variant, block,
                            repeat, fold, permutation
                        )
                    )
                    delta_mse = MSE(
                        y_taxon[test], model.predict(X_permuted)
                    ) - baseline_mse
                    save_grouped_importance(
                        taxon, repeat, fold, variant, block,
                        permutation, delta_mse
                    )

# Pool the five held-out folds within each repeat before calculating RMSE.
repeat_metrics = pooled_out_of_fold_metrics(group_by=["taxon", "repeat", "variant"])
repeat_RMSE_change = paired_percent_change_from_full_model(
    repeat_metrics,
    metric="RMSE",
    formula="100 * (alternative - full) / full",
    pair_by=["taxon", "repeat"],
)

# Average the 30 permutations within fold, folds within repeat, then calculate
# climate minus measured-anthropogenic importance for each repeat.
repeat_contrast = aggregate_grouped_importance_in_order(
    permutation_to_fold="mean",
    fold_to_repeat="mean",
    contrast="climate minus anthropogenic delta MSE",
)

# Descriptive intervals use the five repeat-level estimates within each plotted
# taxon-by-variant or taxon-by-contrast group.
summaries = summarize_repeat_level_values(
    [repeat_RMSE_change, repeat_contrast],
    statistic="mean",
    interval="two-sided t",
    level=0.95,
    n_repeats=5,
)

draw_panel_a(horizontal_VIF_bars, reference_lines=[5,10])
draw_panel_b(repeat_RMSE_change, small_circles=True, mean_diamonds=True,
             descriptive_95_intervals=True, reference_lines=[-1,0,1])
draw_panel_c(repeat_contrast, small_circles=True, mean_diamonds=True,
             descriptive_95_intervals=True, reference_line=0)
export_png_and_LZW_tiff(dpi=600)
