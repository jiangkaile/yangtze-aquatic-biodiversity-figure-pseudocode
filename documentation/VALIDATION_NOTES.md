# Validation notes

## General acceptance principle

The pseudocode preserves analytical intent and traceable decisions; it does not guarantee byte-for-byte or pixel-for-pixel reproduction. A future executable implementation should define numerical tolerances before comparing outputs and should investigate differences rather than forcing agreement by undocumented edits.

## Fig. 4

The exact final heatmaps depend on validated Spearman correlation and P-value matrices that are treated as inputs. Regenerating these matrices from a different preprocessing pathway can change values, ordering, and significance symbols.

## Fig. 5

- The algorithms and hyperparameters in `CONFIG` are fixed values from the traced analysis, not instructions to retune.
- Gradient-boosting models use TreeSHAP; the SVR uses approximate KernelSHAP with a sampled background and finite `nsamples`.
- Approximate KernelSHAP can produce small run-to-run changes, especially among low-importance variables. The final manuscript display should therefore use the validated stored order after verifying that it contains the same feature set as the computed ranking.
- The historical workflow median-imputed predictors before the split. If missing predictor values occurred, this can leak information across splits. A future reimplementation should report the missingness check and, where needed, place imputation inside each training split/fold.
- Diagnostic five-fold predictions and the fixed 80/20 SHAP fit answer different questions and should not be conflated.

## Figs. S12-S13

Negative adjusted fractions are set to zero and the remaining displayed components are normalized to 100%. These are presentation transformations and must not be mistaken for unconstrained raw adjusted R2 fractions.

## Fig. S14

The significance display reflects individual driver-level PERMANOVA P values from 999 permutations. No across-driver multiplicity correction was identified in the traced workflow.

## Fig. S18

- All paired variants use the same 117 complete sites and the same five repeats of five-fold cross-validation.
- The original selected algorithms and **fixed tuned hyperparameters** are reused. Models are fitted anew in each training fold; hyperparameters are not retuned.
- PET residualization is trained on air temperature and precipitation within each training fold and is then applied to that fold's held-out data.
- Percentage RMSE change is calculated after pooling held-out predictions across the five folds within each repeat.
- Grouped permutation importance jointly permutes all columns in a block 30 times within held-out folds. Climate-minus-anthropogenic contrasts are descriptive model-based comparisons.
- The five repeat-level values are shown as small circles; diamonds and error bars represent their mean and descriptive two-sided 95% t interval. These are not inferential population confidence intervals.
- The sensitivity analysis tests prediction and grouped-importance robustness. It does not recalculate variable-specific SHAP rankings or mediation coefficients.

