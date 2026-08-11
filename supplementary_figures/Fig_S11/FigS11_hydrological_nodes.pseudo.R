# NON-EXECUTABLE PSEUDOCODE
# Fig. S11: environmental discontinuities and diversity across hydrological nodes.
# The calculations are traceable to the water-quality longitudinal and regional
# diversity scripts; the final two-panel assembly itself was not separately saved.

data <- read_authorized_site_table()
data$site_id <- row_number(data)

# Panel a: longitudinal DO and TP gradients.
node_data <- pivot_longer(
  select(data, site_id, dissolved_oxygen, total_phosphorus),
  c(dissolved_oxygen, total_phosphorus),
  names_to="parameter",
  values_to="value"
)

panel_a <- ggplot(node_data, aes(site_id, value, color=parameter)) +
  geom_point(alpha=0.65) +
  geom_smooth(method="loess", formula=y~x, span=0.35,
              show_95_percent_interval=TRUE) +
  geom_vline(xintercept=c(39, 78), linetype="dashed") +
  annotate_text(x=39, label="Three Gorges Dam") +
  annotate_text(x=78, label="Tidal boundary") +
  use_separate_y_scales_or_facets_for_DO_and_TP()

# Panel b: Shannon diversity across the pre-specified regions.
diversity <- bind_rows(
  data.frame(
    taxon="Phytoplankton",
    region=site_regions(data$site_id, c(39,78), c("I","II","III")),
    shannon=data$phytoplankton_shannon
  ),
  data.frame(
    taxon="Zooplankton",
    region=site_regions(data$site_id, c(39,78), c("I","II","III")),
    shannon=data$zooplankton_shannon
  ),
  data.frame(
    taxon="Macrozoobenthos",
    region=site_regions(data$site_id, c(20,40), c("A","B","C")),
    shannon=data$macrozoobenthos_shannon
  )
)

for each taxon:
  omnibus <- kruskal_test(shannon ~ region)
  pairwise <- all_pairwise_wilcoxon_tests(shannon ~ region, exact=FALSE)
  pairwise <- adjust_p_values(pairwise, method="Bonferroni")

panel_b <- ggplot(diversity, aes(region, shannon, fill=region)) +
  geom_boxplot() +
  geom_jitter(width=0.15, alpha=0.62) +
  facet_wrap(taxon, scales="free_y") +
  add_brackets_for_adjusted_p_below_0_05()

arrange(panel_a, panel_b, nrow=2)
export_tiff(dpi=600, compression="LZW")

