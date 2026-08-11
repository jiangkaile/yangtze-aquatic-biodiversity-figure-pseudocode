# NON-EXECUTABLE PSEUDOCODE
# Fig. 4: driver-matrix variance partitioning and taxon-specific correlation heatmaps.

run_four_matrix_vpa <- function(input_workbook, response_column) {
  response <- read_sheet(input_workbook, response_column)
  climate <- read_sheet(input_workbook, "climate matrix")
  water_quality <- read_sheet(input_workbook, "water-quality matrix")
  topography <- read_sheet(input_workbook, "topographic matrix")
  anthropogenic <- read_sheet(input_workbook, "anthropogenic matrix")

  complete <- complete_cases(response, climate, water_quality, topography, anthropogenic)
  response <- response[complete]
  matrices <- standardize_predictor_matrices(
    climate[complete], water_quality[complete],
    topography[complete], anthropogenic[complete]
  )

  partition <- vegan_varpart(
    response,
    matrices$climate,
    matrices$water_quality,
    matrices$topography,
    matrices$anthropogenic
  )
  return(extract_adjusted_R2_fractions(partition))
}

vpa_phyto <- run_four_matrix_vpa(phytoplankton_vpa_input, response_column)
vpa_zoo <- run_four_matrix_vpa(zooplankton_vpa_input, response_column)
vpa_benthos <- run_four_matrix_vpa(macrozoobenthos_vpa_input, response_column)

# Render the Venn-style partitions using the extracted adjusted fractions.
panels_a_to_c <- draw_four_set_VPA_diagrams(
  Phytoplankton=vpa_phyto,
  Zooplankton=vpa_zoo,
  Macrozoobenthos=vpa_benthos
)

make_correlation_heatmap <- function(correlation_matrix, p_value_matrix, taxon) {
  # The source plotting code reads precomputed Spearman-r and P-value matrices.
  # The script producing those input matrices was not located.
  long <- join(
    pivot_longer(correlation_matrix, value_name="Spearman_r"),
    pivot_longer(p_value_matrix, value_name="P_value"),
    by=c("driver", "response")
  )
  long$stars <- case_when(
    P_value < 0.001 ~ "***",
    P_value < 0.01 ~ "**",
    P_value < 0.05 ~ "*",
    TRUE ~ ""
  )

  ggplot(long, aes(response, driver, fill=Spearman_r)) +
    geom_tile(color="white") +
    geom_text(aes(label=stars), fontface="bold") +
    scale_fill_gradient2(low="blue", mid="white", high="red",
                         midpoint=0, limits=c(-1,1)) +
    label_predictors_and_responses()
}

panel_d <- make_correlation_heatmap(phyto_r, phyto_p, "Phytoplankton")
panel_e <- make_correlation_heatmap(zoo_r, zoo_p, "Zooplankton")
panel_f <- make_correlation_heatmap(benthos_r, benthos_p, "Macrozoobenthos")

arrange_top_row(panels_a_to_c)
arrange_bottom_row(panel_d, panel_e, panel_f)
export_tiff(dpi=600, compression="LZW")

