# Predict case-mix-standardized systolic blood pressure across BMI

For each BMI, replaces every complete-case participant's BMI with that
value, then averages the fitted means over their observed covariates.
The interval is a pointwise normal-approximation confidence interval for
that average, conditional on the observed case mix, using the HC3
sandwich covariance. It is neither a prediction interval for individuals
nor a causal or national population estimate. Predictions outside
observed BMI support are rejected.

## Usage

``` r
predict_nhanes(object, bmi = NULL, model = "spline", level = 0.95, sex = NULL)
```

## Arguments

- object:

  A list returned by
  [`fit_nhanes_models()`](https://elnchen.github.io/finalproject/reference/fit_nhanes_models.md).

- bmi:

  Numeric BMI values. Defaults to a grid between the 1st and 99th
  percentiles of complete-case BMI to avoid emphasizing sparse extremes.

- model:

  One of `"linear"`, `"spline"`, `"interaction"`, `"age_spline"`.

- level:

  Confidence level strictly between 0 and 1.

- sex:

  Optional observed Gender level; for the interaction model, fixes
  Gender to that value while standardizing other covariates over all
  participants. Defaults to the observed Gender distribution.

## Value

A data frame with BMI, model, estimate, std_error, lower, and upper.

## Examples

``` r
fit <- fit_nhanes_models()
predict_nhanes(fit, bmi = c(25, 30))
#>   BMI  model estimate std_error    lower    upper
#> 1  25 spline 125.3206 0.5083384 124.3242 126.3169
#> 2  30 spline 125.3845 0.4226990 124.5560 126.2130
```
