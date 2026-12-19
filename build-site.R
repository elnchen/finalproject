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
pkgdown::clean_site(force = TRUE)
pkgdown::build_site(new_process = FALSE, install = FALSE, preview = FALSE, quiet = FALSE)
# Keep the README's public links useful in a local preview as well.
homepage <- readLines("docs/index.html", warn = FALSE)
homepage <- gsub('<a href="https://elnchen.github.io/finalproject/', '<a href="',
                 homepage, fixed = TRUE)
writeLines(homepage, "docs/index.html", useBytes = TRUE)
