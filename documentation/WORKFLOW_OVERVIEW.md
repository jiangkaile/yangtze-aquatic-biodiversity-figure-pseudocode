# Workflow overview

## 1. Input authorization and schema checks

Obtain the authorized site-level tables and intermediate matrices. Validate field names, units, site identifiers, row order, temporal window, spatial support, missing-value codes, and taxonomic-group alignment before any calculation.

## 2. Shared preprocessing

Apply only transformations explicitly represented in the relevant pseudocode. Preserve the fixed regional boundaries, upstream-to-downstream order, abundance filtering rules, complete-case definitions, and PET terminology. Record every omitted site and the reason for omission.

## 3. Descriptive and community analyses

- Generate site-level relative composition for Fig. 1b-d.
- Compute regional richness, density, and Shannon comparisons for Fig. 2.
- Calculate Bray-Curtis dissimilarities and PCoA for Fig. 3a-c.
- Calculate VPA and read the validated correlation/P-value matrices for Fig. 4.
- Generate water-quality, WQI, PCNM, AEM, Mantel, and PERMANOVA outputs for the supported supplementary figures.

## 4. Machine learning and SHAP

For Fig. 5, use the taxon-specific feature lists, algorithms, and fixed tuned hyperparameters shown in the pseudocode. Preserve the traced split and diagnostic procedures. Use the final validated feature-order table when rendering the manuscript figure; a new approximate KernelSHAP run is a sensitivity calculation, not an automatic replacement for that order.

## 5. PET robustness analysis

For Fig. S18, use the same 117 complete sites and identical repeated-CV partitions for all paired variants. Fit every model anew within each training fold while keeping the selected algorithm and tuned hyperparameters fixed. Estimate PET residualization in the training fold only and apply it to the held-out fold. Jointly permute predictor blocks within each held-out fold using distinct deterministic seeds.

## 6. Validation

Check sample counts, feature sets, region labels, response distributions, fixed hyperparameters, fold identities, random seeds, numerical summaries, and displayed feature order. Apply the acceptance principles in [`VALIDATION_NOTES.md`](VALIDATION_NOTES.md).

## 7. Rendering and release

Render figures without adding unsupported annotations. Confirm captions and terminology against the final manuscript. Run the privacy, link, manifest, and archive-integrity checks in [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md).

