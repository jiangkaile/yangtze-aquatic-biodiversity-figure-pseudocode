# NON-EXECUTABLE PSEUDOCODE
# Fig. 3a-c: PCoA of community composition.
# Fig. 3d-f ternary beta-diversity panels are excluded because their source
# calculation/drawing code was not identified.

make_pcoa <- function(site_by_taxon_table, taxon_columns, taxon_name) {
  community <- select(site_by_taxon_table, all_of(taxon_columns))
  community <- pmax(community, 0)

  # Remove sites with no abundance in the selected taxonomic columns.
  keep <- rowSums(community, na.rm=TRUE) > 0
  community <- community[keep, ]
  metadata <- site_by_taxon_table[keep, ]

  bray_curtis <- vegdist(community, method="bray")
  ordination <- cmdscale(bray_curtis, eig=TRUE, k=2)
  positive_eigenvalues <- ordination$eig[ordination$eig > 0]
  axis_1_percent <- 100 * ordination$eig[1] / sum(positive_eigenvalues)
  axis_2_percent <- 100 * ordination$eig[2] / sum(positive_eigenvalues)

  scores <- data.frame(
    PCoA1=ordination$points[,1],
    PCoA2=ordination$points[,2],
    site_id=metadata$site_id,
    taxon=taxon_name
  )
  scores$region <- define_region_from_site(scores$site_id, taxon_name)
  return(scores, axis_1_percent, axis_2_percent)
}

phyto <- make_pcoa(phytoplankton_table, phytoplankton_taxon_columns, "Phytoplankton")
zoo <- make_pcoa(zooplankton_table, zooplankton_taxon_columns, "Zooplankton")
benthos <- make_pcoa(macrozoobenthos_table, benthic_taxon_columns, "Macrozoobenthos")

scores <- bind_rows(phyto$scores, zoo$scores, benthos$scores)

ggplot(scores, aes(PCoA1, PCoA2, color=region, fill=region)) +
  horizontal_and_vertical_zero_lines() +
  stat_ellipse(type="t", polygon_alpha=0.12) +
  geom_point(shape=21, black_outline=TRUE) +
  facet_by_taxon_with_axis_variance_labels() +
  export_tiff(dpi=600, compression="LZW")

