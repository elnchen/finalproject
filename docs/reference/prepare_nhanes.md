# Prepare a participant-level NHANES teaching cohort

Removes repeat participant IDs from the resampled
[`NHANES::NHANES`](https://rdrr.io/pkg/NHANES/man/NHANES.html) teaching
data (the bundled version 2.1.0 snapshot), restricts age, derives
smoking status, and records complete-case exclusions. Duplicate IDs must
agree on every analysis source variable. Never smokers have
`Smoke100 == "No"`; their missing `SmokeNow` is structural and is not
treated as missing smoking status. These unweighted, deduplicated
teaching data do not support nationally representative or survey-design
inference.

## Usage

``` r
prepare_nhanes(data = NULL, min_age = 40)
```

## Arguments

- data:

  A data frame with ID, Age, BMI, BPSysAve, Gender, Race1, Smoke100,
  SmokeNow, and SurveyYr. Defaults to the bundled analysis-variable
  extract of
  [`NHANES::NHANES`](https://rdrr.io/pkg/NHANES/man/NHANES.html) version
  2.1.0, so upstream package updates cannot silently change the input.
  See `inst/extdata/nhanes-provenance.txt`.

- min_age:

  Minimum age in years, inclusive; defaults to 40.

## Value

A list with `eligible` (unique age-eligible participants), `analysis`
(complete cases), `flow` (sample accounting), and `missingness`.

## Examples

``` r
cohort <- prepare_nhanes()
cohort$flow
#>                              stage     n
#> 1              Input teaching rows 10000
#> 2         Repeated ID rows removed  3221
#> 3              Unique participants  6779
#> 4                      Missing age     0
#> 5         Younger than minimum age  3900
#> 6        Age-eligible participants  2879
#> 7 Incomplete model records removed   137
#> 8           Primary complete cases  2742
```
