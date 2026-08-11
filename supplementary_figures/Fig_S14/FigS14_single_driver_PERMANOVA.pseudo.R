# NON-EXECUTABLE PSEUDOCODE
# Fig. S14: explained variance from single-driver PERMANOVA.

driver_categories <- list(
  Climate=c("air_temperature", "PET", "precipitation"),
  Water_quality=c(
    "water_temperature", "pH", "conductivity", "dissolved_oxygen",
    "CODMn", "total_phosphorus", "dissolved_phosphorus",
    "orthophosphate", "dissolved_total_nitrogen", "chlorophyll_a"
  ),
  Topography=c("elevation", "slope"),
  Anthropogenic=c(
    "cropland", "forestland", "grassland", "impervious_surface",
    "human_activity_index"
  )
)

single_driver_results <- function(site_by_taxon_table, taxon_columns, taxon_name) {
  community <- pmax(site_by_taxon_table[taxon_columns], 0)
  keep <- rowSums(community, na.rm=TRUE) > 0
  community <- community[keep, ]
  predictors <- site_by_taxon_table[keep, ]

  results <- empty_table()
  for driver in available_predefined_drivers(predictors, driver_categories):
    standardized_driver <- standardize(predictors[driver])
    set_random_seed(123)
    test <- vegan_adonis2(
      community ~ standardized_driver,
      distance="Bray-Curtis",
      permutations=999
    )
    append(results, {
      taxon: taxon_name,
      driver: driver,
      driver_category: category_of(driver),
      R2: test.R2[driver],
      explained_variance_percent: 100 * test.R2[driver],
      p_value: test.p_value[driver],
      significance: significance_stars(test.p_value[driver])
    })
  return(results)
}

results <- bind_rows(
  single_driver_results(phytoplankton_table, phytoplankton_taxa, "Phytoplankton"),
  single_driver_results(zooplankton_table, zooplankton_taxa, "Zooplankton"),
  single_driver_results(macrozoobenthos_table, benthic_taxa, "Macrozoobenthos")
)

top_ten <- results %>%
  group_by(taxon) %>%
  slice_max(explained_variance_percent, n=10, with_ties=FALSE)

ggplot(top_ten, aes(explained_variance_percent, reorder(driver, explained_variance_percent),
                    fill=driver_category)) +
  geom_col() +
  geom_text(label=paste(round(explained_variance_percent,1), significance)) +
  facet_wrap(taxon, scales="free_y", ncol=1) +
  label_x_axis("Explained variance from single-driver PERMANOVA (R2, %)")

export_tiff(dpi=600, compression="LZW")

