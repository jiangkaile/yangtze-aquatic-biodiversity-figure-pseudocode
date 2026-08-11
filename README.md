# Figure-analysis pseudocode package

Version 1.0.0 (4 August 2026)

Associated manuscript: *Climate Outweighs Anthropogenic Impacts in Shaping Yangtze Planktonic and Benthic Biodiversity under Protection Initiative*.

This public method-transparency package documents the calculation and plotting workflows that could be traced to existing analysis scripts for the manuscript figures and supplementary figures. It is designed to show how the reported analyses were structured without distributing restricted site-level observations, private filesystem paths, or document-editing utilities.

Chinese guidance is available in [`README_中文.md`](README_中文.md).

## Important scope statement

The files ending in `.pseudo.R` and `.pseudo.py` are deliberately non-executable pseudocode. They preserve identifiable data flow, model choices, fixed hyperparameters, random seeds, resampling rules, statistical tests, transformation rules, and plotting logic. Undefined helper functions such as `read_authorized_site_table()` represent operations that require the authorized input data described in the documentation.

This archive is not a one-click reproduction package. Exact reproduction additionally requires the authorized site-level data, final validated intermediate tables, executable source code, and a version-locked software environment.

## Package contents

- `main_figures/`: pseudocode for supported main-figure analyses.
- `supplementary_figures/`: pseudocode for supported supplementary-figure analyses.
- `documentation/`: conventions, figure coverage, data dictionary, workflow, validation notes, release limitations, citation guidance, and release checklist.
- `MANIFEST.md`: human-readable inventory of every public file.

## Figure coverage

| Scope | Included |
|---|---|
| Main figures | Fig. 1b-d, Fig. 2, Fig. 3a-c, Fig. 4, and Fig. 5 |
| Supplementary figures | Fig. S1, S11, S12, S13, S14, and S18 |

No pseudocode was invented for figures lacking a traceable scientific calculation or plotting source. Fig. 1a, Fig. 3d-f, Fig. 6, Figs. S2-S10, and Figs. S15-S17 are therefore not represented. Their omission does not imply that they were excluded from the manuscript; it means that no sufficiently reliable calculation/drawing source was available for a defensible public pseudocode reconstruction.

See [`documentation/FIGURE_CODE_AUDIT.md`](documentation/FIGURE_CODE_AUDIT.md) for the complete figure-by-figure assessment.

## Key methodological conventions

- The climate predictor is consistently named **potential evapotranspiration (PET)**. Historical internal labels such as `ET` or `Evapotranspiration(mm)` refer to the same predictor only where explicitly documented.
- Fig. 5 uses the taxon-specific algorithms and fixed tuned hyperparameters selected in the original analysis. TreeSHAP is used for the gradient-boosting models; approximate KernelSHAP is used for the SVR model.
- Exact Fig. 5 display order should follow the final validated SHAP summary used for the manuscript. A fresh approximate KernelSHAP run may cause small rank changes among low-importance variables and should not silently replace the published order.
- Fig. S18 uses the same 117 complete cases, the same selected algorithms, fixed tuned hyperparameters, and identical repeated cross-validation partitions across model specifications.
- PET orthogonalization in Fig. S18 is fitted in each training fold and then applied to the corresponding held-out fold.
- Fig. S18 grouped permutation importance jointly permutes the climate or measured-anthropogenic block 30 times within each held-out fold.
- Fig. S18 intervals are descriptive intervals across five repeat-level estimates, not population-level confidence intervals.

## How to use this archive

1. Start with [`documentation/DOCUMENTATION_INDEX.md`](documentation/DOCUMENTATION_INDEX.md) and [`documentation/PSEUDOCODE_CONVENTIONS.md`](documentation/PSEUDOCODE_CONVENTIONS.md).
2. Use [`documentation/FIGURE_CODE_INDEX.md`](documentation/FIGURE_CODE_INDEX.md) to locate the relevant pseudocode.
3. Review [`documentation/DATA_DICTIONARY.md`](documentation/DATA_DICTIONARY.md) and [`documentation/DATA_REQUIREMENTS.md`](documentation/DATA_REQUIREMENTS.md) before translating a workflow into executable code.
4. Follow [`documentation/WORKFLOW_OVERVIEW.md`](documentation/WORKFLOW_OVERVIEW.md) for preprocessing, analysis, validation, and rendering order.
5. Read [`documentation/VALIDATION_NOTES.md`](documentation/VALIDATION_NOTES.md) before interpreting rerun differences.
6. Preserve every limitation described in [`documentation/PUBLIC_RELEASE_NOTES.md`](documentation/PUBLIC_RELEASE_NOTES.md).

## Reuse and citation

The pseudocode and documentation are licensed under the Creative Commons Attribution 4.0 International License (CC BY 4.0). Redistribution and adaptation are permitted with appropriate credit, a link to the license, and an indication of changes. See [`LICENSE.md`](LICENSE.md) and [`documentation/CITATION.md`](documentation/CITATION.md).

## Contact and data access

The pseudocode package contains no raw observations. Requests for authorized data or executable analysis materials should follow the Data availability and Code availability statements in the associated manuscript.
