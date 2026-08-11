# Public release notes

## Release purpose

This package supports peer review and method inspection. It documents traceable analytical and plotting logic without exposing restricted observations, local filesystem information, or document-editing utilities.

It is not a one-click reproduction archive. Exact numerical and pixel-level reproduction additionally requires authorized data, executable source code, validated intermediate outputs, and version-locked software environments.

## Analysis-specific qualifications

1. **Fig. 2:** tests use complete observations, whereas the traced plotting workflow suppresses density observations above fixed taxon-specific display thresholds. This display rule is retained in the pseudocode and should be explicitly justified or removed in a future executable release.
2. **Fig. 4:** the VPA calculation and heatmap rendering are traceable, but the exact upstream workflow creating all final correlation and P-value matrices was not located. Those matrices are therefore declared inputs.
3. **Fig. 5:** the workflow uses a fixed 80/20 split for the fitted SHAP model and a separate shuffled five-fold procedure for diagnostic out-of-fold predictions. TreeSHAP is used for gradient-boosting models and approximate KernelSHAP for the SVR model.
4. **Fig. 5 ordering:** exact display order follows the final validated manuscript analysis. Fresh approximate KernelSHAP calculations may slightly change ranks among low-importance variables and must not silently replace the validated order.
5. **Fig. 5 imputation:** the traced workflow median-imputed missing predictors before the train-test split. A future executable implementation should confirm that imputation was unnecessary or fit imputation within each training split/fold to avoid preprocessing leakage.
6. **Figs. S12-S13:** negative adjusted fractions are truncated at zero and displayed fractions are rescaled to sum to 100%. This transformation must remain visible.
7. **Fig. S14:** one PERMANOVA is run per driver with 999 permutations. The traced source does not apply a multiple-testing correction across drivers; significance symbols represent individual-test P values.
8. **Fig. S18 intervals:** error bars are descriptive two-sided t intervals across five repeat-level estimates, not population-level confidence intervals.
9. **Fig. S18 model fitting:** all variants use the same 117 complete cases, selected algorithms, fixed tuned hyperparameters, and identical five-repeat/five-fold partitions. Hyperparameters are not re-tuned; each model is newly fitted within each training fold.
10. **Fig. S18 residualization and permutation:** PET residualization is estimated only in the training fold and applied to its held-out fold. Each block permutation has a deterministic seed indexed by taxon, variant, block, repeat, fold, and permutation number.
11. **Fig. S18 scope:** the sensitivity models do not recompute variable-specific SHAP rankings or mediation coefficients.

## Terminology

The regional climate predictor is named **potential evapotranspiration (PET)** throughout this package. Historical internal labels such as `ET` or `Evapotranspiration(mm)` refer to PET only where explicitly documented.

## Redistribution

No raw observations are distributed. The pseudocode and documentation are licensed under the MIT License, which permits reuse, modification, and redistribution provided that the copyright and permission notices are retained. See [`../LICENSE.md`](../LICENSE.md).
