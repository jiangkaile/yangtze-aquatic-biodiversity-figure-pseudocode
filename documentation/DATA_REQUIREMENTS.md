# Data requirements

This archive contains no raw or derived observations. Translating the pseudocode into an executable workflow requires authorized, site-aligned inputs and the metadata described below.

## Core inputs

- A stable `site_id`, sampling order, longitude, latitude, and the hydrological-region definitions used in the analysis.
- Site-by-taxon abundance or composition matrices for phytoplankton, zooplankton, and macrozoobenthos.
- Site-level richness, density, and Shannon-diversity outcomes for each taxonomic group.
- The regional-climate, water-quality, topographic, land-cover, and human-activity predictors listed in [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md).
- The taxon-specific feature lists, response vectors, selected algorithms, fixed tuned hyperparameters, and final validated Fig. 5 feature order.
- The four predictor matrices and response vectors used for Fig. 4 variation partitioning.
- The precomputed Spearman correlation and P-value matrices used to render the Fig. 4 heatmaps.
- Site-level water-quality index values used for Fig. S1.

## Alignment requirements

All tables must use the same site identifier and verified row order. Each executable analysis should stop if identifiers are duplicated, missing, unexpectedly reordered, or inconsistent across inputs. Biological, climatic, environmental, and anthropogenic measurements must refer to the temporal window and spatial support specified by the study metadata.

## Missing values and transformations

Missing-value rules must be declared before analysis. Silent zero-filling, unit conversion, row deletion, or transformation is not acceptable. For Fig. 5, the traced historical workflow median-imputed predictors before the 80/20 split; the implication of that choice is documented in [`VALIDATION_NOTES.md`](VALIDATION_NOTES.md). For Fig. S18, the analysis uses the same 117 complete sites for all paired model variants.

## Minimum requirements for a future executable release

An executable release should add:

1. authorized input files or a documented access mechanism;
2. a machine-readable schema with units, valid ranges, missing-value codes, transformations, temporal windows, and spatial support;
3. version-locked R and Python environments;
4. executable scripts or notebooks;
5. final validated intermediate tables and feature-order files;
6. expected output checksums or numerical acceptance tolerances.

