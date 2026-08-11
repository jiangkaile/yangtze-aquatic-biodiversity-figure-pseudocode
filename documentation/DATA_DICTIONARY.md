# Data dictionary

This dictionary defines the conceptual fields expected by the pseudocode. It is not a substitute for the authoritative study metadata. Units marked **source verification required** must be confirmed from the original data dictionary before executable release; the package does not infer them silently.

## Site metadata

| Canonical field | Role | Expected format or unit | Validation |
|---|---|---|---|
| `site_id` | Stable site key and longitudinal order | Unique identifier; ordered consistently | No duplicates; match across every table |
| `longitude` | Spatial coordinate | Decimal degrees, WGS84 unless source states otherwise | Plausible range and coordinate reference system verified |
| `latitude` | Spatial coordinate | Decimal degrees, WGS84 unless source states otherwise | Plausible range and coordinate reference system verified |
| `region` | Prespecified hydrological group | Categorical | Reproduce manuscript boundaries; do not infer from coordinates |

## Biological responses

| Canonical field | Role | Expected format or unit | Validation |
|---|---|---|---|
| `*_taxon_abundance` | Site-by-taxon community matrices | Non-negative abundance; source unit required | Taxon names unique; zero-abundance rows handled as stated |
| `*_richness` | Taxon richness per site | Count | Integer or documented derived count; non-negative |
| `*_density` | Organism density per site | Source verification required | Preserve any explicit plotting conversion, such as phytoplankton `/10000` |
| `*_shannon` | Shannon diversity per site | Dimensionless index | State logarithm base and abundance basis in executable metadata |

The `*` prefix represents `phytoplankton`, `zooplankton`, or `macrozoobenthos`.

## Regional climate and topography

| Canonical field | Meaning | Expected unit | Validation |
|---|---|---|---|
| `air_temperature` | Regional air temperature | degrees Celsius | Temporal aggregation and source product required |
| `PET` | Potential evapotranspiration | millimetres over the stated period | Confirm PET product/method and temporal aggregation |
| `precipitation` | Regional precipitation | millimetres over the stated period | Confirm accumulation period |
| `elevation` | Site or catchment elevation | metres | State datum and spatial aggregation |
| `slope` | Site or catchment slope | Source verification required (degrees or percent) | Do not convert without metadata |

## Water-quality predictors

| Canonical field | Meaning | Typical unit to verify against source | Validation |
|---|---|---|---|
| `water_temperature` | Water temperature | degrees Celsius | Sampling timing required |
| `pH` | Acidity/alkalinity | pH units | Valid measurement range and calibration |
| `conductivity` | Electrical conductivity | microsiemens per centimetre | Temperature compensation status required |
| `dissolved_oxygen` | Dissolved oxygen | milligrams per litre | Measurement basis required |
| `turbidity` | Turbidity | NTU | Instrument/method required |
| `CODMn` | Permanganate chemical oxygen demand | milligrams per litre | Analytical method required |
| `total_nitrogen` | Total nitrogen | milligrams per litre | Method and detection limit required |
| `dissolved_total_nitrogen` | Dissolved total nitrogen | milligrams per litre | Filtration definition required |
| `nitrate_nitrogen` | Nitrate as nitrogen | milligrams per litre | Confirm reporting basis |
| `ammonia_nitrogen` | Ammonia/ammonium as nitrogen | milligrams per litre | Confirm reporting basis |
| `total_phosphorus` | Total phosphorus | milligrams per litre | Method and detection limit required |
| `dissolved_total_phosphorus` / `dissolved_phosphorus` | Dissolved phosphorus measure | milligrams per litre | Resolve source-field definition before merging aliases |
| `phosphate_phosphorus` / `orthophosphate` | Orthophosphate measure | milligrams per litre | Resolve source-field definition and reporting basis |
| `chlorophyll_a` | Chlorophyll-a | Source verification required | Extraction method and unit required |
| `water_quality_index` / `WQI` | Composite water-quality index | Dimensionless unless source specifies otherwise | Formula, direction, components, and missing-value rule required |

Alias pairs are shown because traceable historical workflows used different internal names. An executable implementation must map aliases explicitly and verify that they represent the same measurement; it must not concatenate them by name alone.

## Land cover and human activity

| Canonical field | Meaning | Expected format or unit | Validation |
|---|---|---|---|
| `cropland` | Cropland cover | Fraction or percent; source verification required | Consistent denominator and spatial buffer/catchment |
| `forestland` | Forest cover | Fraction or percent; source verification required | Same as above |
| `shrub` | Shrub cover | Fraction or percent; source verification required | Same as above |
| `grassland` | Grassland cover | Fraction or percent; source verification required | Same as above |
| `water_landcover` | Surface-water cover | Fraction or percent; source verification required | Distinguish predictor from sampled river water |
| `barren_land` | Barren-land cover | Fraction or percent; source verification required | Same as above |
| `impervious_surface` | Impervious cover | Fraction or percent; source verification required | Same as above |
| `human_activity_index` | Composite human-activity intensity | Dimensionless index unless source specifies otherwise | Formula, range, and direction required |

## Required intermediate objects

| Object | Used by | Required metadata |
|---|---|---|
| Taxon-specific feature lists | Fig. 5 | Exact feature names and order |
| Final validated SHAP display order | Fig. 5 | Taxon, feature set, generating analysis version |
| Fixed tuned model specifications | Figs. 5 and S18 | Algorithm, every hyperparameter, seed, software version |
| Four predictor matrices and response vectors | Fig. 4 | Site identifiers, transformations, complete-case rule |
| Spearman correlation and P-value matrices | Fig. 4 | Driver and response labels, sample count, computation version |
| Repeated-CV partitions | Fig. S18 | Site IDs for every repeat/fold; seed and partition algorithm |

## Temporal and spatial metadata

Each environmental field must record observation or aggregation dates, climatic reference period, spatial resolution, extraction rule, catchment/buffer definition, and site-matching method. These details are necessary to distinguish PET's catchment water-balance information from the thermal signal represented by air temperature.

