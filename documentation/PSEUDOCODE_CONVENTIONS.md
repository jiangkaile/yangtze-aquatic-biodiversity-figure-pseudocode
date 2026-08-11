# Pseudocode conventions

## Status

Files ending in `.pseudo.R` and `.pseudo.py` are explanatory method records. They intentionally resemble R or Python but are not promised to parse, import, or run.

## Placeholder operations

Names such as `read_authorized_site_table()`, `read_final_validated_feature_order()`, `draw_*()`, `report()`, and `save_*()` denote required operations whose exact implementation depends on controlled inputs or the original plotting environment. They are not omitted third-party functions.

## Canonical variables

Field names are normalized conceptual identifiers. A future executable implementation must map source columns explicitly, validate aliases, preserve units, and retain stable site identifiers. In particular, `PET` means potential evapotranspiration; historical `ET` labels must not be interpreted as a different predictor.

## Statistical language

- `fixed tuned hyperparameters` means that the hyperparameters selected in the original analysis are reused without re-tuning.
- `instantiate_fresh_model()` means model coefficients or fitted trees are estimated anew from the current training fold.
- `identical partitions` means the same repeat/fold site assignments are used for paired model variants.
- `descriptive 95% interval` in Fig. S18 means the two-sided t interval calculated from five repeat-level estimates; it is not a population-level confidence interval.

## Rendering

Drawing helpers represent plot geometry, labels, palettes, panel arrangement, and export settings. They do not imply a particular graphics library. No main title should be added unless it appears in the validated manuscript figure.

## Translation to executable code

An executable translation must add imports, package versions, input schemas, path configuration, error handling, tests, logged sample counts, numerical tolerances, and output metadata. It should not replace traceable historical decisions without labelling the change as a new analysis.

