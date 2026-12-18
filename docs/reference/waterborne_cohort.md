# Select comparable single-system drinking water outbreaks

Select comparable single-system drinking water outbreaks

## Usage

``` r
waterborne_cohort(data)
```

## Arguments

- data:

  A data frame returned by
  [`clean_waterborne()`](https://elnchen.github.io/finalproject/reference/clean_waterborne.md).

## Value

A list with `data`, sequential inclusion `flow`, and
`candidate_missingness`. The reference system is Individual/Private.
Geography uses the four
[`datasets::state.region`](https://rdrr.io/r/datasets/state.html) groups
with North Central renamed Midwest; Washington, DC is South. Territories
and multistate records are excluded because this analysis has no single
state region for them. Periods are 1971–1989, 1990–2008, and 2009
onwards (NORS began 2009). Counts must be positive integers; the
packaged snapshot has minimum two.

## Examples

``` r
data(waterborne)
cohort <- waterborne_cohort(clean_waterborne(waterborne))
cohort$flow
#>                                     stage retained excluded_at_stage
#> 1                             All records    66713                 0
#> 2              Primary mode exactly Water     3106             63607
#> 3         Exposure exactly Drinking water     1256              1850
#> 4              Single target water system      792               464
#> 5                      Known state region      782                10
#> 6                   Valid year since 1971      782                 0
#> 7 Observed positive integer illness count      782                 0
```
