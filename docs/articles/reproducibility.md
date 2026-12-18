# Reproduction and data provenance

## Abstract

This project implements the two analyses in the original proposal as
reusable R functions and executable Quarto articles. It uses a frozen
extract of the NHANES teaching dataset and the CDC snapshot inherited
from the course template; neither analysis silently downloads updated
outcome data. The published tables, figures and findings are generated
from the data when the project is reproduced. The articles describe the
exclusions, model assumptions and limits on interpretation; substantial
AI assistance is documented separately.

## Data and provenance

The [NHANES
analysis](https://elnchen.github.io/finalproject/articles/nhanes_analysis.md)
uses a frozen ten-column extract of
[`NHANES::NHANES`](https://rdrr.io/pkg/NHANES/man/NHANES.html) from
package version 2.1.0, based on the 2009–2010 and 2011–2012 surveys. The
extract and its provenance manifest are in `inst/extdata/`. It is a
resampled teaching dataset, so the analysis deduplicates participant
identifiers and does not claim survey-weighted national estimates. The
article explains the smoking skip patterns and the common complete-case
population. The analysis uses this bundled extract regardless of the
version of NHANES installed on the reader’s machine.

The [waterborne
analysis](https://elnchen.github.io/finalproject/articles/waterborne_analysis.md)
uses `data/waterborne.rda` inherited unchanged from the instructor’s
template. The file contains mixed modes of transmission, not only
waterborne outbreaks. The article identifies the source dataset, the
drinking-water/system restrictions, coverage, missingness, geographic
exclusions and the effect of unusually large outbreaks. The original
download date is not recorded in the template, so it is not claimed
here.

The checksums below identify the actual inputs. These hashes identify
file contents, not a retrieval date or verification of every original
surveillance record.

Code

``` r

library(finalproject)
data("waterborne", package = "finalproject")
snapshot <- readRDS(system.file("extdata", "nhanes-2.1.0.rds", package = "finalproject"))
data.frame(
  input = c("NHANES package", "NHANES rows", "NHANES unique IDs", "CDC snapshot records"),
  value = c("2.1.0 (frozen extract)", nrow(snapshot),
            length(unique(snapshot$ID)), length(waterborne))
)
```

                     input                  value
    1       NHANES package 2.1.0 (frozen extract)
    2          NHANES rows                  10000
    3    NHANES unique IDs                   6779
    4 CDC snapshot records                  66713

Code

``` r

knitr::kable(utils::read.csv(system.file("results", "input-checksums.csv", package = "finalproject")))
```

| path                          | md5                              |
|:------------------------------|:---------------------------------|
| data/waterborne.rda           | 7e8efb51490a532ebe9982fe48d0f970 |
| inst/extdata/nhanes-2.1.0.rds | 5e307900ff030f438b6b34c55ff39d0b |

## Run locally

Use R 4.3 or newer and install the packages listed in DESCRIPTION.
Quarto is required to render the website. From the repository root:

Code

``` bash
Rscript -e 'install.packages(c("MASS", "ggplot2", "knitr", "testthat", "rmarkdown", "pkgdown", "quarto", "roxygen2", "pkgload"))'
Rscript reproduce.R
R CMD build .
R CMD check --no-manual finalproject_0.1.0.tar.gz
Rscript build-site.R
```

`reproduce.R` loads the package source, runs the tests and analyses, and
writes numerical results and home-page figures. `build-site.R` installs
the local package in an ignored local library and rebuilds `docs/`,
including all Quarto articles. It can detect Quarto bundled with RStudio
on macOS, or use Quarto from PATH on other systems.

The GitHub Actions workflow repeats reproduction, package checking, and
the website build. It uploads a site preview artifact. The course’s
Pages configuration uses `main` and `/docs`, so successful CI alone does
not publish a new site: the generated `docs/` files must be included in
the reviewed main-branch changes.

## Review before publishing

Read the [AI
disclosure](https://elnchen.github.io/finalproject/articles/ai-disclosure.md)
and `REVIEW_BEFORE_SUBMISSION.md` in the repository. This is a
substantial AI-assisted draft; course-policy acceptability and student
understanding are not established by successful execution. Once the
teaching team and student have resolved that issue, verify the live
[GitHub Pages site](https://elnchen.github.io/finalproject/), the
repository About website URL and the enabled Issues feature. Notify the
instructor after the work is ready; no message is sent by the scripts.

## Computing environment

Code

``` r

sessionInfo()
```

    R version 4.3.2 (2023-10-31)
    Platform: aarch64-apple-darwin20 (64-bit)
    Running under: macOS 15.6.1

    Matrix products: default
    BLAS:   /Library/Frameworks/R.framework/Versions/4.3-arm64/Resources/lib/libRblas.0.dylib
    LAPACK: /Library/Frameworks/R.framework/Versions/4.3-arm64/Resources/lib/libRlapack.dylib;  LAPACK version 3.11.0

    locale:
    [1] C.UTF-8/C.UTF-8/C.UTF-8/C/C.UTF-8/C.UTF-8

    time zone: America/New_York
    tzcode source: internal

    attached base packages:
    [1] stats     graphics  grDevices utils     datasets  methods   base

    other attached packages:
    [1] finalproject_0.1.0

    loaded via a namespace (and not attached):
     [1] compiler_4.3.2    fastmap_1.2.0     cli_3.6.5         tools_4.3.2
     [5] htmltools_0.5.8.1 yaml_2.3.10       rmarkdown_2.28    knitr_1.48
     [9] jsonlite_2.0.0    xfun_0.47         digest_0.6.35     rlang_1.1.6
    [13] evaluate_1.0.5   
