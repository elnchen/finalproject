# Run from repository root: Rscript reproduce.R
# Inputs are frozen course snapshots; this script never refreshes outcome data.
if (!file.exists("DESCRIPTION")) stop("Run this script from the repository root.")
pkgload::load_all(".", quiet = TRUE)
if (!"--skip-tests" %in% commandArgs(trailingOnly = TRUE)) {
  testthat::test_local(".", reporter = "summary", stop_on_failure = TRUE)
}
dir.create("inst/results", recursive = TRUE, showWarnings = FALSE)
dir.create("man/figures", recursive = TRUE, showWarnings = FALSE)
write_table <- function(x, name) {
  utils::write.csv(x, file.path("inst/results", paste0(name, ".csv")), row.names = FALSE)
}

nhanes <- prepare_nhanes()
nhanes_fit <- fit_nhanes_models(nhanes)
write_table(nhanes$flow, "nhanes-flow")
write_table(nhanes$missingness, "nhanes-missingness")
write_table(nhanes_fit$comparison, "nhanes-model-comparison")
write_table(nhanes_fit$linear_bmi, "nhanes-linear-bmi")
write_table(nhanes_fit$robust_tests, "nhanes-robust-tests")
write_table(nhanes_fit$diagnostics, "nhanes-diagnostics")

data("waterborne", package = "finalproject")
water <- waterborne_cohort(clean_waterborne(waterborne))
water_fit <- fit_waterborne_models(water$data)
write_table(water$flow, "waterborne-flow")
write_table(water$candidate_missingness, "waterborne-missingness")
write_table(water_fit$comparison, "waterborne-model-comparison")
write_table(waterborne_sensitivity(water$data), "waterborne-sensitivity")
water_etiology <- fit_waterborne_models(water$data, include_etiology = TRUE)
write_table(water_etiology$comparison, "waterborne-etiology-model-comparison")

curves <- rbind(predict_nhanes(nhanes_fit, model = "linear"),
                predict_nhanes(nhanes_fit, model = "spline"))
curves$model <- factor(curves$model, levels = c("linear", "spline"),
                       labels = c("Linear BMI", "Natural spline"))
p1 <- ggplot2::ggplot(curves, ggplot2::aes(BMI, estimate, color = model, fill = model)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = lower, ymax = upper), alpha = 0.13, color = NA) +
  ggplot2::geom_line(linewidth = 1) +
  ggplot2::scale_color_manual(values = c("#18665D", "#BE6A27")) +
  ggplot2::scale_fill_manual(values = c("#18665D", "#BE6A27")) +
  ggplot2::labs(title = "BMI and systolic blood pressure",
    subtitle = sprintf("%s adults aged 40+ | standardized to observed covariates", format(nrow(nhanes_fit$data), big.mark = ",")),
    x = expression(BMI~(kg/m^2)), y = "Fitted systolic BP (mmHg)", color = NULL, fill = NULL,
    caption = "Pointwise HC3 95% intervals. Unweighted teaching sample; observational associations.") +
  ggplot2::theme_minimal(base_size = 13) +
  ggplot2::theme(legend.position = "bottom", panel.grid.minor = ggplot2::element_blank(),
                 plot.title = ggplot2::element_text(face = "bold"))
ggplot2::ggsave("man/figures/nhanes-overview.png", p1, width = 8, height = 4.8, dpi = 180, bg = "white")

p2 <- ggplot2::ggplot(water$data, ggplot2::aes(water_type, illnesses, fill = water_type)) +
  ggplot2::geom_boxplot(outlier.alpha = 0.4, width = 0.5) +
  ggplot2::scale_y_log10(labels = function(x) format(x, big.mark = ",", scientific = FALSE)) +
  ggplot2::scale_fill_manual(values = c("#BE6A27", "#18665D")) +
  ggplot2::labs(title = "Reported drinking-water outbreak sizes",
    subtitle = sprintf("%s outbreaks | illness counts vary by several orders of magnitude", nrow(water$data)),
    x = NULL, y = "Reported illnesses per outbreak (log scale)",
    caption = "Reported outbreaks only. No population denominator; the largest outbreak is retained.") +
  ggplot2::theme_minimal(base_size = 13) +
  ggplot2::theme(legend.position = "none", panel.grid.minor = ggplot2::element_blank(),
                 plot.title = ggplot2::element_text(face = "bold"))
ggplot2::ggsave("man/figures/waterborne-overview.png", p2, width = 8, height = 4.8, dpi = 180, bg = "white")

inputs <- c("data/waterborne.rda", "inst/extdata/nhanes-2.1.0.rds")
inputs <- inputs[file.exists(inputs)]
write_table(data.frame(path = inputs, md5 = unname(tools::md5sum(inputs))), "input-checksums")
capture.output(sessionInfo(), file = "inst/results/session-info.txt")
cat("\nReproduced both analyses. Tables: inst/results/; figures: man/figures/.\n")
print(nhanes_fit$comparison)
print(water_fit$comparison)
