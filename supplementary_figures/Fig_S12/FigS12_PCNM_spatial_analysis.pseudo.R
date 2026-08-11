# NON-EXECUTABLE PSEUDOCODE
# Fig. S12: PCNM/environment spatial analysis.

data <- read_authorized_site_table()
coordinates <- select(data, longitude, latitude)
responses <- list(
  Phytoplankton=data$phytoplankton_shannon,
  Zooplankton=data$zooplankton_shannon,
  Macrozoobenthos=data$macrozoobenthos_shannon
)
water_quality <- select(
  data,
  water_temperature, pH, conductivity, dissolved_oxygen, turbidity,
  CODMn, total_nitrogen, total_phosphorus, nitrate_nitrogen,
  ammonia_nitrogen, phosphate_phosphorus, chlorophyll_a
)

# Keep coordinates, all responses, and water-quality variables aligned on one
# declared complete-case set before constructing distance matrices.
complete <- complete_cases(coordinates, water_quality, responses)
coordinates_complete <- coordinates[complete, ]
water_quality_complete <- water_quality[complete, ]
responses_complete <- lapply(responses, function(y) y[complete])

geographic_distance <- haversine_distance_matrix(coordinates_complete) / 1000
response_distances <- lapply(responses_complete, function(y) euclidean_distance(y))

# Distance-decay data: ten geographic-distance classes.
for each taxon_response_distance:
  divide_pairwise_geographic_distances_into_10_equal_width_classes()
  for each distance_class with at least 10 pairs:
    pearson_result <- cor_test(
      geographic_distance_pairs,
      response_dissimilarity_pairs,
      method="Pearson"
    )
    store(mean_distance, pearson_r, p_value, number_of_pairs)

# PCNM spatial variables; retain the first five available vectors.
pcnm_result <- pcnm(as_distance(geographic_distance))
spatial_predictors <- first_columns(pcnm_result$vectors, maximum=5)

environment_z <- standardize(water_quality_complete)
space <- spatial_predictors

variance_partition <- function(y, environment_z, space) {
  full <- rda(y ~ environment_z + space)
  pure_environment <- adjusted_R2(rda(y ~ environment_z + Condition(space)))
  pure_space <- adjusted_R2(rda(y ~ space + Condition(environment_z)))
  shared <- adjusted_R2(full) - pure_environment - pure_space
  residual <- 1 - adjusted_R2(full)

  truncate_negative_fractions_at_zero()
  rescale_four_fractions_to_sum_to_100_percent()
  return(pure_environment, shared, pure_space, residual)
}

for each taxon, y in responses_complete:
  fractions <- variance_partition(y, environment_z, space)
  store_variance_partition(taxon, fractions)

for each water_quality_variable in water_quality_complete:
  variable_distance <- euclidean_distance(variable)
  result <- mantel_test(
    as_distance(geographic_distance),
    variable_distance,
    method="Pearson",
    permutations=999,
    random_seed=123
  )
  store_Mantel_r_and_p_value()

environment_distance <- euclidean_distance(environment_z)
for each taxon, response_distance in response_distances:
  full_mantel <- mantel_test(response_distance, geographic_distance,
                             permutations=999)
  partial_mantel <- partial_mantel_test(
    response_distance,
    geographic_distance,
    conditioning_distance=environment_distance,
    permutations=999
  )
  compare_full_and_partial_Mantel_r()

panel_a <- stacked_barplot_of_variance_partition_fractions()
panel_b <- horizontal_barplot_of_environmental_Mantel_r()
panel_c <- grouped_barplot_of_full_vs_partial_Mantel_r()
panel_d <- line_plot_of_distance_class_Pearson_r()
arrange_four_panels(panel_a, panel_b, panel_c, panel_d)
export_tiff(dpi=600, compression="LZW")
