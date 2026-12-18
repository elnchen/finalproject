# Fit linear and natural-spline BMI models on identical complete cases

Fits unweighted ordinary least squares models adjusted for age, the
data's binary Gender variable, Race1, never/former/current smoking, and
survey cycle. A prespecified three-degree-of-freedom BMI spline is the
default. Returns conventional nested F comparisons, Gaussian AIC, HC3
robust covariance and coefficient intervals, and exploratory
sex-interaction and nonlinear-age sensitivity models. None of these
calculations incorporates NHANES survey weights, clustering, or
stratification.

## Usage

``` r
fit_nhanes_models(cohort = prepare_nhanes(), spline_df = 3L)
```

## Arguments

- cohort:

  A list returned by
  [`prepare_nhanes()`](https://elnchen.github.io/finalproject/reference/prepare_nhanes.md).

- spline_df:

  Integer degrees of freedom for the BMI natural spline, at least 2.
  Defaults to 3; not selected by searching significance levels.

## Value

A list containing `data`, `models`, `comparison`, `nonlinearity`,
`sex_interaction`, `robust_tests`, `covariance`, `linear_bmi`, and
`diagnostics`. Confidence intervals in `linear_bmi` use HC3 and a normal
approximation; nested F-test p-values use the conventional homoskedastic
model.

## Examples

``` r
fit <- fit_nhanes_models()
fit$comparison
#>                 model    n parameters      AIC adjusted_r_squared delta_AIC
#> 1          Linear BMI 2742         12 23433.37          0.1388206 11.887145
#> 2          BMI spline 2742         14 23433.14          0.1395201 11.650267
#> 3   BMI spline by sex 2742         17 23421.49          0.1441003  0.000000
#> 4 BMI and age splines 2742         16 23431.48          0.1406637  9.993425
```
