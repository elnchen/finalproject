# BMI and systolic blood pressure after age 40

## Abstract

Among adults aged 40 or older in the NHANES teaching data, this analysis
compares linear and spline associations between BMI and systolic blood
pressure. Deduplication leaves 2879 eligible participants and 2742
complete cases.

The adjusted linear association is 0.138 mmHg per BMI unit (HC3 95% CI
0.020 to 0.255). The spline improves AIC by 0.24; its HC3 nonlinearity
test has p=0.508.

Evidence for a common nonlinear curve is limited. Sex interaction and
influence checks suggest the shape is sensitive to model choices. These
results describe the retained teaching sample, without national or
causal interpretation.

## Objective

Higher body weight is associated with higher blood-pressure risk,
although BMI measures body size imperfectly ([National Heart, Lung, and
Blood Institute, n.d.](#ref-nhlbi-bmi)). A meta-analysis of 25
randomized trials found lower blood pressure after weight reduction
([Neter et al. 2003](#ref-neter2003)).

Here the question is whether a spline describes the cross-sectional
BMI–blood pressure association better than a straight line after
adjustment for age, recorded sex, race/ethnicity, smoking, and survey
cycle.

A straight line assumes the same association for BMI differences of
20–25 and 35–40. A spline relaxes this assumption.

## Data

The package’s educational data cover 2009–2010 and 2011–2012 ([Pruim
2015](#ref-nhanes-package)). The bundled version 2.1.0 extract is stored
in `inst/extdata/nhanes-2.1.0.rds`; its provenance file records the
source and checksum.

The 10,000-row resample repeats participant IDs. Each ID is retained
once after checking agreement on analysis variables.

Removing these repetitions changes the resample’s population
approximation; the analysis therefore describes the retained
participants.

Show reproducible R code

``` r

knitr::kable(cohort$flow, col.names = c("Stage", "Number"))
```

| Stage                            | Number |
|:---------------------------------|-------:|
| Input teaching rows              |  10000 |
| Repeated ID rows removed         |   3221 |
| Unique participants              |   6779 |
| Missing age                      |      0 |
| Younger than minimum age         |   3900 |
| Age-eligible participants        |   2879 |
| Incomplete model records removed |    137 |
| Primary complete cases           |   2742 |

Participant counts and exclusions.

The teaching extract lacks survey weights, strata, and clusters. Cycle
adjustment cannot replace them, so estimates and uncertainty do not
incorporate the original survey design ([Centers for Disease Control and
Prevention, n.d.](#ref-nhanes-weights)).

### Variables and missingness

`BPSysAve` summarizes examination systolic blood-pressure readings in
mmHg. BMI is in kg/m². Age is top-coded at 80. `Gender` records female
or male sex; `Race1` retains Black, Hispanic, Mexican, White, and Other
labels.

Smoking status uses both questionnaire variables: `Smoke100 = No`
indicates fewer than 100 lifetime cigarettes; among those answering yes,
`SmokeNow = No` means former and yes means current smoking.

“Never” below refers to the lifetime threshold. Missing `SmokeNow` for
this group is a questionnaire skip, so it does not exclude them from
complete cases ([Pruim 2015](#ref-nhanes-package)).

Show reproducible R code

``` r

knitr::kable(cohort$missingness, digits = 2,
             col.names = c("Variable", "Missing n", "Missing percent"))
```

| Variable | Missing n | Missing percent |
|:---------|----------:|----------------:|
| BPSysAve |       107 |            3.72 |
| BMI      |        36 |            1.25 |
| Age      |         0 |            0.00 |
| Gender   |         0 |            0.00 |
| Race1    |         0 |            0.00 |
| Smoking  |         0 |            0.00 |
| SurveyYr |         0 |            0.00 |

Missing model variables among eligible participants; counts can overlap.

Complete-case analysis removes 137 participants (4.8%). The comparison
below uses available values, with separate BMI and blood-pressure
denominators.

Selection can distort the association when completeness depends on blood
pressure after adjustment.

Show reproducible R code

``` r

in_primary <- cohort$eligible$ID %in% d$ID
selection <- do.call(rbind, lapply(c(TRUE, FALSE), function(keep) {
  x <- cohort$eligible[in_primary == keep, ]
  data.frame(Group = if (keep) "Primary complete cases" else "Excluded incomplete cases",
             N = nrow(x), Mean_age = mean(x$Age),
             Female_percent = 100 * mean(x$Gender == "female"),
             BMI_n = sum(!is.na(x$BMI)), Mean_BMI = mean(x$BMI, na.rm = TRUE),
             SBP_n = sum(!is.na(x$BPSysAve)), Mean_SBP = mean(x$BPSysAve, na.rm = TRUE))
}))
knitr::kable(selection, digits = 2)
```

| Group | N | Mean_age | Female_percent | BMI_n | Mean_BMI | SBP_n | Mean_SBP |
|:---|---:|---:|---:|---:|---:|---:|---:|
| Primary complete cases | 2742 | 58.44 | 51.39 | 2742 | 29.2 | 2742 | 125.65 |
| Excluded incomplete cases | 137 | 59.36 | 57.66 | 101 | 28.8 | 30 | 126.33 |

Included and excluded participants; means use available values.

## Descriptive results

BMI groups use adult screening cutoffs of 18.5, 25, and 30 ([National
Heart, Lung, and Blood Institute, n.d.](#ref-nhlbi-bmi)). Regression
retains continuous BMI.

Show reproducible R code

``` r

by_bmi <- do.call(rbind, lapply(levels(d$BMICategory), function(group) {
  x <- d[d$BMICategory == group, ]
  data.frame(BMI_group = group, N = nrow(x), Mean_age = mean(x$Age),
             Mean_BMI = mean(x$BMI), Mean_SBP = mean(x$BPSysAve),
             SD_SBP = sd(x$BPSysAve), Female_percent = 100 * mean(x$Gender == "female"),
             Current_smoking_percent = 100 * mean(x$Smoking == "Current"))
}))
knitr::kable(by_bmi, digits = 2)
```

| BMI_group | N | Mean_age | Mean_BMI | Mean_SBP | SD_SBP | Female_percent | Current_smoking_percent |
|:---|---:|---:|---:|---:|---:|---:|---:|
| Below 18.5 | 36 | 59.50 | 17.59 | 120.75 | 25.20 | 75.00 | 47.22 |
| 18.5 to \<25 | 672 | 58.71 | 22.55 | 125.25 | 21.24 | 56.99 | 23.51 |
| 25 to \<30 | 1000 | 58.51 | 27.42 | 125.45 | 17.05 | 44.40 | 16.00 |
| 30 or above | 1034 | 58.17 | 35.64 | 126.27 | 18.08 | 53.68 | 14.89 |

Complete-case characteristics by BMI group. SBP is in mmHg.

Show reproducible R code

``` r

categorical <- do.call(rbind, lapply(c("Gender", "Race1", "Smoking", "SurveyYr"), function(nm) {
  tab <- table(d[[nm]])
  data.frame(Variable = nm, Category = names(tab), N = as.integer(tab),
             Percent = 100 * as.integer(tab) / nrow(d))
}))
knitr::kable(categorical, digits = 1)
```

| Variable | Category |    N | Percent |
|:---------|:---------|-----:|--------:|
| Gender   | female   | 1409 |    51.4 |
| Gender   | male     | 1333 |    48.6 |
| Race1    | Black    |  389 |    14.2 |
| Race1    | Hispanic |  163 |     5.9 |
| Race1    | Mexican  |  226 |     8.2 |
| Race1    | White    | 1761 |    64.2 |
| Race1    | Other    |  203 |     7.4 |
| Smoking  | Never    | 1436 |    52.4 |
| Smoking  | Former   |  817 |    29.8 |
| Smoking  | Current  |  489 |    17.8 |
| SurveyYr | 2009_10  | 1469 |    53.6 |
| SurveyYr | 2011_12  | 1273 |    46.4 |

Adjustment-variable distributions among complete cases.

Show reproducible R code

``` r

long <- rbind(data.frame(Value = d$BMI, Variable = "BMI (kg/m²)"),
               data.frame(Value = d$BPSysAve, Variable = "Systolic BP (mmHg)"))
ggplot(long, aes(x = Value)) +
  geom_histogram(bins = 35, fill = "#276B80", color = "white") +
  facet_wrap(~Variable, scales = "free", nrow = 1) +
  labs(x = NULL, y = "Participants")
```

![](nhanes_analysis_files/figure-html/distributions-1.png)

BMI and systolic blood pressure among complete cases; panels use
separate scales.

Show reproducible R code

``` r

ggplot(d, aes(BMI, BPSysAve)) +
  geom_point(alpha = 0.16, size = 1.2, color = "#276B80") +
  labs(x = "BMI (kg/m²)", y = "Observed systolic BP (mmHg)")
```

![](nhanes_analysis_files/figure-html/raw-association-1.png)

Observed BMI and systolic blood pressure before adjustment.

## Models

Both primary models use the same complete cases:

``` math
E(\mathrm{SBP}_i\mid X_i)=\beta_0+f(\mathrm{BMI}_i)+
\beta_A\mathrm{Age}_i+\beta_S\mathrm{Sex}_i+
\boldsymbol\beta_R^T\mathrm{Race1}_i+
\boldsymbol\beta_C^T\mathrm{Smoking}_i+\beta_Y\mathrm{Cycle}_i.
```

The linear model sets $`f(b)=\beta_Bb`$. The prespecified spline uses
`ns(BMI, df = 3)`: three basis coefficients, two knots at BMI quantiles,
and linear tails ([R Core Team, n.d.](#ref-r-splines)). A sensitivity
model also gives age a three-degree-of-freedom spline.

Show reproducible R code

``` r

cohort <- prepare_nhanes()
fit <- fit_nhanes_models(cohort, spline_df = 3)
fit$models$linear$call
```

    stats::lm(formula = BPSysAve ~ BMI + Age + Gender + Race1 + Smoking +
        SurveyYr, data = d, na.action = stats::na.fail)

Show reproducible R code

``` r

fit$models$spline$call
```

    stats::lm(formula = BPSysAve ~ splines::ns(BMI, df = spline_df) +
        Age + Gender + Race1 + Smoking + SurveyYr, data = d, na.action = stats::na.fail)

Smaller AIC indicates better penalized fit on the observed data. The
nested F-test assumes independent, constant-variance errors.

HC3 covariance allows unequal variance and accounts for leverage
([Zeileis and Lumley, n.d.](#ref-sandwich-hc3)). It supplies coefficient
and curve intervals and joint Wald tests. The nonlinearity test covers
the spline’s two departures from a straight line.

Show reproducible R code

``` r

knitr::kable(fit$comparison, digits = c(0, 0, 0, 2, 3, 2))
```

| model               |    n | parameters |      AIC | adjusted_r_squared | delta_AIC |
|:--------------------|-----:|-----------:|---------:|-------------------:|----------:|
| Linear BMI          | 2742 |         12 | 23433.37 |              0.139 |     11.89 |
| BMI spline          | 2742 |         14 | 23433.14 |              0.140 |     11.65 |
| BMI spline by sex   | 2742 |         17 | 23421.49 |              0.144 |      0.00 |
| BMI and age splines | 2742 |         16 | 23431.48 |              0.141 |      9.99 |

Same-sample model comparison. Parameters include residual variance;
delta AIC uses the best of all four models. The last two are
sensitivities.

The spline reduces AIC by 0.24, adding two parameters. The nested test
gives F = 2.11 (2, 2729 df), p=0.121; HC3 gives p = 0.508.

Show reproducible R code

``` r

knitr::kable(fit$robust_tests, digits = c(0, 2, 0, 4))
```

| test              | chi_squared |  df | p_value |
|:------------------|------------:|----:|--------:|
| BMI nonlinearity  |        1.35 |   2 |  0.5082 |
| BMI spline by sex |       11.04 |   3 |  0.0115 |

HC3 joint Wald tests.

The linear association is 0.138 mmHg per BMI unit (95% HC3 CI 0.020 to
0.255). This equals 0.69 mmHg per five units (CI 0.10 to 1.27).

### Adjusted curves

Each curve averages fitted means after setting everyone’s BMI to the
plotted value while retaining their other covariates.

Pointwise HC3 intervals describe uncertainty in that mean conditional on
this case mix, rather than individual prediction intervals.

Plots show the 1st–99th BMI percentiles to avoid sparse extremes. All
observations remain in model fitting.

Show reproducible R code

``` r

curve <- rbind(predict_nhanes(fit, model = "linear"),
               predict_nhanes(fit, model = "spline"))
ggplot(curve, aes(BMI, estimate, color = model, fill = model)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.14, color = NA) +
  geom_line(linewidth = 0.9) +
  scale_color_manual(values = c(linear = "#276B80", spline = "#B6552F")) +
  scale_fill_manual(values = c(linear = "#276B80", spline = "#B6552F")) +
  labs(x = "BMI (kg/m²)", y = "Standardized mean systolic BP (mmHg)",
       color = "BMI model", fill = "BMI model")
```

![](nhanes_analysis_files/figure-html/adjusted-curves-1.png)

Adjusted mean systolic BP with pointwise 95% HC3 intervals, using the
same case mix.

Show reproducible R code

``` r

selected <- predict_nhanes(fit, bmi = c(20, 25, 30, 35, 40))
knitr::kable(selected[c("BMI", "estimate", "lower", "upper")], digits = 2)
```

| BMI | estimate |  lower |  upper |
|----:|---------:|-------:|-------:|
|  20 |   125.01 | 122.67 | 127.34 |
|  25 |   125.32 | 124.32 | 126.32 |
|  30 |   125.38 | 124.56 | 126.21 |
|  35 |   125.83 | 124.54 | 127.11 |
|  40 |   126.87 | 125.37 | 128.38 |

Adjusted spline-model means and 95% HC3 intervals at selected BMI
values.

## Diagnostics and sensitivity analyses

Show reproducible R code

``` r

old_par <- par(mfrow = c(1, 2), mar = c(4.2, 4.2, 1.2, 0.8))
plot(fitted(fit$models$spline), residuals(fit$models$spline),
     pch = 16, col = grDevices::adjustcolor("#276B80", alpha.f = 0.18),
     xlab = "Fitted systolic BP (mmHg)", ylab = "Residual (mmHg)")
abline(h = 0, lty = 2, col = "grey40")
lines(lowess(fitted(fit$models$spline), residuals(fit$models$spline)), col = "#B6552F", lwd = 2)
qqnorm(rstandard(fit$models$spline), pch = 16,
       col = grDevices::adjustcolor("#276B80", alpha.f = 0.25), main = "")
qqline(rstandard(fit$models$spline), col = "#B6552F", lwd = 2)
```

![](nhanes_analysis_files/figure-html/residual-diagnostics-1.png)

Primary spline residuals and normal Q–Q plot.

Show reproducible R code

``` r

par(old_par)
```

Show reproducible R code

``` r

knitr::kable(fit$diagnostics, digits = 3)
```

| model | residual_sd | max_cooks_distance | n_cooks_above_4_over_n | max_leverage |
|:---|---:|---:|---:|---:|
| linear | 17.318 | 0.023 | 152 | 0.026 |
| spline | 17.311 | 0.194 | 142 | 0.282 |
| interaction | 17.265 | 0.172 | 139 | 0.335 |
| age_spline | 17.299 | 0.173 | 149 | 0.283 |

Residual scale, influence, and leverage. Cook’s distance \>4/n flags
records for inspection.

Residual SD is 17.31 mmHg and adjusted $`R^2`$ is 0.140: most individual
variation remains unexplained. Q–Q tail deviations and influential
records warrant sensitivity checks.

Show reproducible R code

``` r

influence <- data.frame(BMI = d$BMI, Cook = cooks.distance(fit$models$spline))
ggplot(influence, aes(BMI, Cook)) +
  geom_point(alpha = 0.4, color = "#276B80", size = 1.3) +
  geom_hline(yintercept = 4 / nrow(d), linetype = "dashed", color = "#B6552F") +
  labs(x = "BMI (kg/m²)", y = "Cook's distance")
```

![](nhanes_analysis_files/figure-html/influence-plot-1.png)

Primary spline influence by BMI; the dashed line marks Cook’s distance =
4/n.

### Influence and age

One sensitivity refits the models without the participant having the
largest spline Cook’s distance, recalculating knots. The primary fit
retains this record; high influence alone does not establish an error.

Show reproducible R code

``` r

most_influential <- which.max(cooks.distance(fit$models$spline))
reduced <- fit_nhanes_models(list(analysis = d[-most_influential, ]), spline_df = 3)
sensitivity <- do.call(rbind, lapply(list(Primary = fit, One_influential_record_removed = reduced), function(x) {
  data.frame(N = nrow(x$data), Linear_BMI_coefficient = x$linear_bmi$estimate,
             HC3_lower = x$linear_bmi$lower, HC3_upper = x$linear_bmi$upper,
             AIC_improvement_for_spline = x$comparison$AIC[1] - x$comparison$AIC[2],
             HC3_nonlinearity_p = x$robust_tests$p_value[1])
}))
knitr::kable(sensitivity, digits = 3)
```

|  | N | Linear_BMI_coefficient | HC3_lower | HC3_upper | AIC_improvement_for_spline | HC3_nonlinearity_p |
|:---|---:|---:|---:|---:|---:|---:|
| Primary | 2742 | 0.138 | 0.020 | 0.255 | 0.237 | 0.508 |
| One_influential_record_removed | 2741 | 0.147 | 0.028 | 0.265 | 5.255 | 0.060 |

Influence sensitivity. Positive AIC improvement favors the spline within
each sample; AIC is not compared across samples.

The removed record has BMI 81.25 and systolic BP 111 mmHg. Its removal
changes the spline’s AIC advantage from 0.24 to 5.26.

The HC3 nonlinearity p-value changes from 0.508 to 0.060. The positive
linear association is more stable than the evidence for curvature.

Allowing nonlinear age gives AIC 23431.48, versus 23433.14 with linear
age: a modest improvement.

### Sex interaction

The interaction model fits a separate BMI spline for each recorded sex,
sharing other coefficients. AIC falls by 11.65 relative to the common
spline.

The three-degree-of-freedom F-test gives p\<0.001; HC3 gives p=0.011.
This exploratory comparison suggests sex differences but is not adjusted
for multiple testing.

Show reproducible R code

``` r

sex_curves <- do.call(rbind, lapply(levels(d$Gender), function(sex) {
  x <- predict_nhanes(fit, model = "interaction", sex = sex)
  x$Sex <- sex
  x
}))
ggplot(sex_curves, aes(BMI, estimate, color = Sex, fill = Sex)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.14, color = NA) +
  geom_line(linewidth = 0.9) +
  scale_color_manual(values = c(female = "#B6552F", male = "#276B80")) +
  scale_fill_manual(values = c(female = "#B6552F", male = "#276B80")) +
  labs(x = "BMI (kg/m²)", y = "Standardized mean systolic BP (mmHg)")
```

![](nhanes_analysis_files/figure-html/sex-interaction-1.png)

Sex-specific curves with pointwise 95% HC3 intervals, using the same
age, race/ethnicity, smoking, and cycle distribution.

## Interpretation and limitations

Higher BMI has a small positive adjusted linear association with
systolic blood pressure. The common spline adds little in the primary
comparison; sex-specific patterns and influence sensitivity make its
curvature uncertain.

Cross-sectional measurements cannot establish a weight-change effect.
Medication, diet, kidney disease, activity, and socioeconomic conditions
may confound the association.

Treatment can also lower measured blood pressure in higher-risk
participants.

Complete-case selection may bias results. Age top-coding, broad
race/ethnicity categories, and binary recorded sex limit adjustment.
Sparse BMI tails limit curve precision.

Fit comparisons are in-sample, without external predictive validation.

Deduplication and unavailable survey-design information restrict
interpretation to this teaching sample.

## Reproduce

Run `Rscript reproduce.R` from the repository root. Expand the code
panels for table and figure calculations.

## References

Centers for Disease Control and Prevention. n.d. “NHANES Tutorials:
Weighting.” Accessed December 18, 2026.
<https://wwwn.cdc.gov/nchs/nhanes/tutorials/weighting.aspx>.

National Heart, Lung, and Blood Institute. n.d. “Heart-Healthy Living:
Aim for a Healthy Weight.” Accessed December 18, 2026.
<https://www.nhlbi.nih.gov/health/heart-healthy-living/healthy-weight>.

Neter, Judith E., Bianca E. Stam, Frans J. Kok, Diederick E. Grobbee,
and Johanna M. Geleijnse. 2003. “Influence of Weight Reduction on Blood
Pressure: A Meta-Analysis of Randomized Controlled Trials.”
*Hypertension* 42 (5): 878–84.
<https://doi.org/10.1161/01.HYP.0000094221.86888.AE>.

Pruim, Randall. 2015. *NHANES: Data from the US National Health and
Nutrition Examination Study*.
<https://CRAN.R-project.org/package=NHANES>.

R Core Team. n.d. *Generate a Basis Matrix for Natural Cubic Splines*.
Accessed December 18, 2026.
<https://stat.ethz.ch/R-manual/R-devel/library/splines/html/ns.html>.

Zeileis, Achim, and Thomas Lumley. n.d. *Heteroscedasticity-Consistent
Covariance Matrix Estimation*. Accessed December 18, 2026.
<https://sandwich.r-forge.r-project.org/reference/vcovHC.html>.
