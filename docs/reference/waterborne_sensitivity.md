# Assess the influence of the largest reported drinking water outbreaks

Assess the influence of the largest reported drinking water outbreaks

## Usage

``` r
waterborne_sensitivity(data)
```

## Arguments

- data:

  The complete analysis data from
  [`waterborne_cohort()`](https://elnchen.github.io/finalproject/reference/waterborne_cohort.md).

## Value

A data frame with the same adjusted negative binomial contrast for the
full sample, removal of all observations tied for maximum size, and
removal above the empirical 99th percentile (type 7). Tied values at the
percentile remain; no individual observation is selected arbitrarily.

## Examples

``` r
data(waterborne)
cohort <- waterborne_cohort(clean_waterborne(waterborne))
waterborne_sensitivity(cohort$data)
#>                            analysis removed size_cutoff             model   n
#> 1            All eligible outbreaks       0         Inf Negative binomial 782
#> 2 Remove all maximum-size outbreaks       1      403000 Negative binomial 781
#> 3      Remove above 99th percentile       8        3419 Negative binomial 774
#>        AIC pearson_dispersion mean_count_ratio  lower_95 upper_95
#> 1 7693.342          12.963737         1.263629 0.8737476 1.827483
#> 2 7309.468           5.427364         1.343459 0.9768351 1.847683
#> 3 7045.599           5.443554         1.239060 0.9147569 1.678338
```
