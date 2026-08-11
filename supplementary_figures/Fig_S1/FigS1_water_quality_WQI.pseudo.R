# NON-EXECUTABLE PSEUDOCODE
# Fig. S1: longitudinal water-quality patterns and regional WQI comparison.

data <- read_authorized_site_table()
data$site_id <- row_number(data)
data$region <- case_when(
  site_id <= 39 ~ "Region I",
  site_id <= 78 ~ "Region II",
  TRUE ~ "Region III"
)

water_quality_long <- pivot_longer(
  data,
  columns=c(
    water_temperature, pH, conductivity, dissolved_oxygen, turbidity,
    CODMn, total_nitrogen, dissolved_total_nitrogen, total_phosphorus,
    dissolved_total_phosphorus, nitrate_nitrogen, ammonia_nitrogen,
    phosphate_phosphorus, chlorophyll_a
  ),
  names_to="parameter",
  values_to="value"
)

# Longitudinal panels.
ggplot(water_quality_long, aes(site_id, value)) +
  shade_interval(from=39, to=78, alpha=0.07) +
  geom_vline(xintercept=c(39, 78), linetype="dashed") +
  geom_point(alpha=0.65) +
  geom_smooth(method="loess", formula=y~x, span=0.35,
              show_95_percent_interval=TRUE) +
  facet_wrap(parameter, scales="free_y", ncol=4)

# WQI summary and group tests. Rename the authorized source field explicitly so
# that the analysis variable used below is unambiguous.
wqi <- data %>%
  transmute(site_id, region, WQI=water_quality_index) %>%
  drop_missing(WQI)
regional_summary <- wqi %>%
  group_by(region) %>%
  summarize(n=n(), mean=mean(WQI), sd=sd(WQI), median=median(WQI),
            q1=quantile(WQI, 0.25), q3=quantile(WQI, 0.75))

omnibus <- kruskal_test(WQI ~ region, data=wqi)
pairwise <- all_pairwise_wilcoxon_tests(WQI ~ region, exact=FALSE) %>%
  adjust_p_values(method="Benjamini-Hochberg")

wqi_panel <- ggplot(wqi, aes(region, WQI, fill=region)) +
  geom_boxplot(outlier_shape=NA, alpha=0.62) +
  geom_jitter(width=0.08, alpha=0.72) +
  add_significance_brackets(pairwise) +
  remove_legend()

combine_longitudinal_panels_and_WQI_panel()
export_tiff(dpi=600, compression="LZW")
