# Fit stable Poisson and negative binomial outbreak-size working models

Fit stable Poisson and negative binomial outbreak-size working models

## Usage

``` r
fit_waterborne_models(data, include_etiology = FALSE)
```

## Arguments

- data:

  The complete analysis data from
  [`waterborne_cohort()`](https://elnchen.github.io/finalproject/reference/waterborne_cohort.md).

- include_etiology:

  Add the three-level recorded etiology group?

## Value

A list containing `poisson`, `negative_binomial`, `comparison`, and
`initialization`. Both models use the identical rows and a log link,
with water system, region, and period as predictors. Negative binomial
starting values are obtained by direct likelihood optimization to avoid
divergent IRLS steps for exceptionally large outbreaks, then refined by
[`MASS::glm.nb()`](https://rdrr.io/pkg/MASS/man/glm.nb.html).
`comparison` uses model-based Wald intervals. These are working
comparisons of illness counts among reported outbreaks; neither an
exposure denominator nor population incidence is available.

## Examples

``` r
data(waterborne)
cohort <- waterborne_cohort(clean_waterborne(waterborne))
fits <- fit_waterborne_models(cohort$data)
fits$comparison
#>               model   n         AIC pearson_dispersion mean_count_ratio
#> 1           Poisson 782 3296758.187        31146.15575        59.865157
#> 2 Negative binomial 782    7693.342           12.96374         1.263629
#>     lower_95  upper_95
#> 1 57.4426900 62.389784
#> 2  0.8737476  1.827483
```
