# NON-EXECUTABLE PSEUDOCODE
# Fig. S13: asymmetric eigenvector map (AEM) directional spatial analysis.

data <- read_authorized_site_table_sorted_upstream_to_downstream()
coordinates <- data.frame(site=1:nrow(data), X=data$longitude, Y=data$latitude)

# Directed river links connect each site to the next downstream site.
directed_links <- cbind(from=1:(nrow(data)-1), to=2:nrow(data))
binary_AEM_network <- aem_build_binary(
  coordinates=coordinates,
  directed_links=directed_links,
  remove_equal_y_coordinates=FALSE
)
AEM <- aem(binary_AEM_network, remove_zero_links=TRUE)
AEM_predictors <- first_columns(AEM$vectors, maximum=5)

water_quality <- select(
  data,
  water_temperature, pH, conductivity, dissolved_oxygen, turbidity,
  CODMn, total_nitrogen, total_phosphorus, nitrate_nitrogen,
  ammonia_nitrogen, phosphate_phosphorus, chlorophyll_a
)
responses <- list(
  Phytoplankton=data$phytoplankton_shannon,
  Zooplankton=data$zooplankton_shannon,
  Macrozoobenthos=data$macrozoobenthos_shannon
)
complete <- complete_cases(water_quality, responses)
environment_z <- standardize(water_quality[complete, ])
AEM_complete <- AEM_predictors[complete, ]
responses_complete <- lapply(responses, function(y) y[complete])

for each response in responses_complete:
  full <- rda(response ~ environment_z + AEM_complete)
  pure_environment <- adjusted_R2(
    rda(response ~ environment_z + Condition(AEM_complete))
  )
  pure_AEM <- adjusted_R2(
    rda(response ~ AEM_complete + Condition(environment_z))
  )
  shared_environment_AEM <- adjusted_R2(full) - pure_environment - pure_AEM
  residual <- 1 - adjusted_R2(full)

  truncate_negative_fractions_at_zero()
  rescale_four_fractions_to_sum_to_100_percent()

  AEM_only <- adjusted_R2(rda(response ~ AEM_complete)) * 100
  AEM_after_water_control <- adjusted_R2(
    rda(response ~ AEM_complete + Condition(environment_z))
  ) * 100

  store_taxon_results(
    pure_environment, shared_environment_AEM, pure_AEM, residual,
    AEM_only, AEM_after_water_control
  )

panel_a <- stacked_barplot(
  stored_taxon_results$pure_environment,
  stored_taxon_results$shared_environment_AEM,
  stored_taxon_results$pure_AEM,
  stored_taxon_results$residual
)
panel_b <- grouped_barplot(
  stored_taxon_results$AEM_only,
  stored_taxon_results$AEM_after_water_control,
  labels=c("Full AEM", "Partial AEM controlling water quality")
)

arrange(panel_a, panel_b, nrow=2)
export_tiff(dpi=600, compression="LZW")
