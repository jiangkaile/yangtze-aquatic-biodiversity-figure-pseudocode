# NON-EXECUTABLE PSEUDOCODE
# Fig. 1b-d: site-level relative taxonomic composition.
# Fig. 1a is not represented because the final basemap source code was not found.

phyto_taxa <- c(
  "Bacillariophyta", "Chlorophyta", "Cyanophyta",
  "Pyrrophyta", "Euglenophyta", "Cryptophyta"
)
zoo_taxa <- c("Rotifera", "Cladocera", "Copepoda")
benthos_taxa <- c(
  "Hirudinea", "Oligochaeta", "Polychaeta", "Malacostraca",
  "Insecta", "Bivalvia", "Gastropoda"
)

make_site_composition <- function(community_table, taxon_columns, community_name) {
  values <- select(community_table, site_id, all_of(taxon_columns))
  values[taxon_columns] <- pmax(values[taxon_columns], 0)
  long <- pivot_longer(values, taxon_columns, names_to="taxon", values_to="value")

  long <- long %>%
    group_by(site_id) %>%
    mutate(
      total = sum(value, na.rm=TRUE),
      relative_contribution = ifelse(total > 0, value / total, 0)
    ) %>%
    ungroup() %>%
    mutate(community=community_name)
  return(long)
}

composition <- bind_rows(
  make_site_composition(phytoplankton_table, phyto_taxa, "Phytoplankton"),
  make_site_composition(zooplankton_table, zoo_taxa, "Zooplankton"),
  make_site_composition(macrozoobenthos_table, benthos_taxa, "Macrozoobenthos")
)

# Hydrological region definitions used for plankton.
composition$plankton_region <- case_when(
  site_id <= 39 ~ "I",
  site_id <= 78 ~ "II",
  TRUE ~ "III"
)

# Benthic region definitions used in the source plotting workflow.
composition$benthos_region <- case_when(
  site_id <= 20 ~ "A",
  site_id <= 40 ~ "B",
  TRUE ~ "C"
)

plot_composition_panel <- function(data, ordered_taxa, panel_letter, region_breaks) {
  ggplot(data, aes(x=site_id, y=relative_contribution, fill=taxon)) +
    geom_col(width=0.95) +
    geom_vline(xintercept=region_breaks, linetype="dashed") +
    scale_y_continuous(labels=percent, limits=c(0, 1.10)) +
    scale_x_continuous(limits=c(0.5, 117.5)) +
    use_fixed_taxon_color_mapping(ordered_taxa) +
    annotate_region_labels_above_panel() +
    label_panel(panel_letter)
}

panel_b <- plot_composition_panel(
  filter(composition, community=="Phytoplankton"),
  phyto_taxa, "b", c(39.5, 78.5)
)
panel_c <- plot_composition_panel(
  filter(composition, community=="Zooplankton"),
  zoo_taxa, "c", c(39.5, 78.5)
)
panel_d <- plot_composition_panel(
  filter(composition, community=="Macrozoobenthos"),
  benthos_taxa, "d", c(20.5, 40.5)
)

stack_vertically(panel_b, panel_c, panel_d)
export_tiff(dpi=600, compression="LZW", background="white")

