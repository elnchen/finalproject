# Run from the repository root: Rscript build-site.R
# Quarto must be on PATH (RStudio bundles it under its app/quarto/bin folder).
if (!file.exists("DESCRIPTION")) stop("Run this script from the repository root.")
if (!nzchar(Sys.which("quarto"))) {
  rstudio_quarto <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto"
  if (file.exists(rstudio_quarto)) {
    Sys.setenv(PATH = paste(dirname(rstudio_quarto), Sys.getenv("PATH"), sep = .Platform$path.sep))
  } else stop("Install Quarto and put its executable on PATH before building the site.")
}
dir.create(".local-library", showWarnings = FALSE)
project_library <- normalizePath(".local-library")
.libPaths(c(project_library, .libPaths()))
# Quarto launches fresh R sessions. Export library paths so those sessions
# cannot accidentally load an older globally installed finalproject package.
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
           R_LIBS_USER = project_library)
utils::install.packages(".", repos = NULL, type = "source", lib = project_library)
library(finalproject)

# Rebuild the two figures shown on the home page.
dir.create("man/figures", recursive = TRUE, showWarnings = FALSE)

nhanes <- prepare_nhanes()
nhanes_fit <- fit_nhanes_models(nhanes)

data("waterborne", package = "finalproject")
water <- waterborne_cohort(clean_waterborne(waterborne))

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

pkgdown::clean_site(force = TRUE)
pkgdown::build_site(new_process = FALSE, install = FALSE, preview = FALSE, quiet = FALSE)
# Keep the README's public links useful in a local preview as well.
homepage <- readLines("docs/index.html", warn = FALSE)
homepage <- gsub('<a href="https://elnchen.github.io/finalproject/', '<a href="',
                 homepage, fixed = TRUE)
writeLines(homepage, "docs/index.html", useBytes = TRUE)
