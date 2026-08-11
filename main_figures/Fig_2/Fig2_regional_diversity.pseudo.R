# NON-EXECUTABLE PSEUDOCODE
# Fig. 2: regional richness, density, and Shannon-diversity comparisons.

data <- read_authorized_site_table()
data$site_id <- row_number(data)

long <- bind_rows(
  transmute_phytoplankton(
    data,
    group=site_regions(c(39, 78), labels=c("I", "II", "III")),
    richness=phytoplankton_richness,
    density=phytoplankton_density / 10000,
    shannon=phytoplankton_shannon
  ),
  transmute_zooplankton(
    data,
    group=site_regions(c(39, 78), labels=c("I", "II", "III")),
    richness=zooplankton_richness,
    density=zooplankton_density,
    shannon=zooplankton_shannon
  ),
  transmute_macrozoobenthos(
    data,
    group=site_regions(c(20, 40), labels=c("A", "B", "C")),
    richness=macrozoobenthos_richness,
    density=macrozoobenthos_density,
    shannon=macrozoobenthos_shannon
  )
) %>% pivot_longer(c(richness, density, shannon))

# Omnibus test for each taxon x diversity-metric combination.
overall_tests <- long %>%
  group_by(taxon, metric) %>%
  summarize(p_value=kruskal_test(value ~ group))

# Pairwise tests and family-wise adjustment within each taxon x metric panel.
pairwise_tests <- long %>%
  group_by(taxon, metric) %>%
  all_pairwise_wilcoxon_tests(value ~ group, exact=FALSE) %>%
  adjust_p_values(method="Bonferroni")

# The source plotting script suppressed density observations above fixed display
# thresholds while retaining the complete observations in the statistical tests.
display_data <- long
display_data$plotted_value <- case_when(
  taxon=="Phytoplankton" & metric=="density" & value>100 ~ NA,
  taxon=="Zooplankton" & metric=="density" & value>150 ~ NA,
  taxon=="Macrozoobenthos" & metric=="density" & value>200 ~ NA,
  TRUE ~ value
)

for each taxon in [Phytoplankton, Zooplankton, Macrozoobenthos]:
  for each metric in [richness, density, shannon]:
    panel <- ggplot(subset(display_data, taxon, metric), aes(group, plotted_value)) +
      geom_boxplot(fill=region_color, show_outliers=TRUE) +
      geom_jitter(raw_points, width=0.18, alpha=0.45) +
      add_brackets_for(pairwise_tests where adjusted_p<0.05) +
      use_free_y_scale() +
      label_with_significance_stars()

arrange_nine_panels(rows=3, columns=3)
export_tiff(width=20, height=18, dpi=600, compression="LZW")

