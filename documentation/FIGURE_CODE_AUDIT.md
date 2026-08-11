# Figure-to-code audit

The manuscript and supplementary files were inspected for embedded figures and captions. Candidate historical scripts were then checked for identifiable calculation and plotting logic. Pseudocode was included only when a defensible workflow could be traced; unsupported steps were not reconstructed by inference.

## Main figures

| Figure | Support | Public scope | Traceable basis |
|---|---|---|---|
| Fig. 1 | Partial | Panels b-d: site-level relative taxonomic composition | Site-level composition calculation and stacked-bar rendering |
| Fig. 2 | Full | Regional richness, density, and Shannon-diversity panels; Kruskal-Wallis and pairwise Wilcoxon tests | Regional-diversity calculation and plotting workflow |
| Fig. 3 | Partial | Panels a-c: Bray-Curtis PCoA, explained axis variance, and regional ellipses | PCoA calculation and plotting workflow |
| Fig. 4 | Substantive | Four-matrix VPA and rendering from correlation/P-value matrices | VPA workflow and heatmap renderer; some upstream matrices remain required inputs |
| Fig. 5 | Substantive | Fixed taxon-specific models, diagnostics, SHAP calculation, validated ranking, and combined bar/beeswarm rendering | Taxon-specific machine-learning and SHAP workflow |
| Fig. 6 | None located | Not included | No sufficiently reliable calculation/drawing source was identified for the mediation diagram |

## Supplementary figures

| Figure | Support | Public scope | Traceable basis |
|---|---|---|---|
| Fig. S1 | Substantive | Longitudinal water-quality smoothing and regional WQI comparison | Water-quality and WQI workflows |
| Figs. S2-S10 | None reliable | Not included | Final rasters or assembly operations only |
| Fig. S11 | Substantive | DO/TP longitudinal smoothing and regional Shannon comparisons | Water-quality and diversity workflows |
| Fig. S12 | Full | Distance decay, PCNM/environment VPA, environmental Mantel tests, and partial Mantel comparison | PCNM spatial-analysis workflow |
| Fig. S13 | Full | Directional AEM construction, environment-AEM VPA, and before/after water-quality control | AEM spatial-analysis workflow |
| Fig. S14 | Full | Single-driver PERMANOVA, top-10 ranking, and bar rendering | Driver-level PERMANOVA workflow |
| Fig. S15 | None located | Not included | A final RDA image was located, but no sufficiently reliable calculation/drawing script was identified |
| Fig. S16 | None exact | Not included | SHAP calculation logic exists, but the displayed fitted-curve workflow was not identified |
| Fig. S17 | None exact | Not included | The displayed best-fit selection and R2-summary workflow was not identified |
| Fig. S18 | Full | VIF, paired repeated-CV PET sensitivity, grouped permutation importance, and three-panel plotting | Reviewer-response robustness workflow |

## Support labels

- **Full**: identifiable calculation and plotting logic for the displayed analysis.
- **Substantive**: scientific calculation and primary plotting logic are traceable, but the exact final assembly or an upstream intermediate is not fully traceable.
- **Partial**: only the stated panels are supported.
- **None located/None exact**: no public pseudocode was generated.

This audit describes source traceability, not pixel-level identity with the typeset manuscript.

