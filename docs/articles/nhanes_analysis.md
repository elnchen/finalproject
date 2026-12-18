# BMI and systolic blood pressure after age 40

## Abstract

This study asks whether BMI has a nonlinear association with systolic
blood pressure among adults aged 40 or older in the NHANES educational
dataset. After removing resampled copies of participant IDs, 2879
participants met the age restriction and 2742 had complete model data.
Adjusted linear regression estimated 0.138 mmHg higher systolic blood
pressure per 1 kg/m² higher BMI (HC3 95% confidence interval 0.020 to
0.255). A prespecified natural cubic spline with three degrees of
freedom improved AIC by only 0.24 relative to linear BMI; the HC3 test
of nonlinearity had p=0.508. Thus, these data provide limited support
for a common nonlinear BMI curve. An exploratory sex interaction and an
influential extreme BMI observation show that the shape is sensitive to
modeling choices. This unweighted analysis describes a deduplicated
teaching sample and does not estimate a national population association
or a causal effect.

## Why study this association?

Higher body weight is associated with higher risk of high blood
pressure; BMI is a height-and-weight screening measure rather than a
complete measure of body composition ([National Heart, Lung, and Blood
Institute, n.d.](#ref-nhlbi-bmi)). A meta-analysis of 25 randomized
trials found lower blood pressure after weight reduction, motivating
interest in body size and blood pressure ([Neter et al.
2003](#ref-neter2003)). The present cross-sectional analysis addresses a
different question: associations between people at one examination,
rather than the effect of changing a person’s weight. A straight line
assumes that an increase from BMI 20 to 25 has the same average
blood-pressure association as an increase from 35 to 40. A spline
relaxes that assumption. The question here is whether the added
flexibility improves the description of these data after adjusting for
age, recorded sex, race/ethnicity, smoking, and survey cycle.

The outcome is continuous systolic blood pressure in mmHg (`BPSysAve`),
which summarizes available examination readings according to the package
documentation. This analysis does not classify hypertension or treatment
status, and it does not recommend an individual target BMI or blood
pressure.

## Data provenance and participant accounting

The `NHANES` R package provides the 2009–2010 and 2011–2012 cycles as an
adapted educational dataset ([Pruim 2015](#ref-nhanes-package)). This
run uses a bundled analysis-variable extract of package version 2.1.0,
frozen in `inst/extdata/nhanes-2.1.0.rds` with source and checksum
recorded in `inst/extdata/nhanes-provenance.txt`. Its `NHANES` object is
a 10,000-row resample and contains repeated participant IDs. To honor
the proposal’s one-person-one-observation unit,
[`prepare_nhanes()`](https://elnchen.github.io/finalproject/reference/prepare_nhanes.md)
retains one copy of each ID after checking that repeated IDs agree on
analysis variables. That removes resampling multiplicities, so the
package’s approximation to a population sample no longer applies. The
target of the present description is the retained teaching participants.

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

Participant accounting. Removal counts and remaining sample sizes are
labeled separately.

The educational `NHANES` object omits the weights, strata, and cluster
identifiers needed for design-based analysis. CDC explains why weights
and survey design matter for population estimates ([Centers for Disease
Control and Prevention, n.d.](#ref-nhanes-weights)). Survey cycle
adjustment does not replace those design variables. A future research
analysis would rebuild the cohort from original CDC files and use the
correct examination weights and complex survey design. Neither the
standard errors nor the p-values here incorporate that design.

### Variables and missingness

BMI is in kg/m². Age is in years and is top-coded at 80. `Gender` is the
package’s binary recorded-sex variable, with female and male categories;
the term sex below refers to that variable. `Race1` combines the
package’s Black, Hispanic, Mexican, White, and Other categories,
retaining its original labels. It is an adjustment variable reflecting
demographic and social context, not a biological explanation for
differences. Survey cycle is included as a two-level factor.

Smoking is derived before assessing complete cases: `Smoke100 == "No"`
means never smoked 100 lifetime cigarettes, `Smoke100 == "Yes"` and
`SmokeNow == "No"` means former smoker, and both yes means current
smoker. The word never is shorthand for that lifetime threshold. Missing
`SmokeNow` among never smokers is a questionnaire skip, not missing
smoking status. This distinction avoids excluding never smokers or
misclassifying former smokers ([Pruim 2015](#ref-nhanes-package)).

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

Missing model variables among unique participants aged 40 or older.
Counts overlap across variables.

The primary analysis excludes participants missing any model variable:
137 people (4.8% of age-eligible participants). Complete-case analysis
can be biased if completeness depends on the outcome after conditioning
on the covariates. The following table compares retained and excluded
participants using each available variable; the denominators for BMI and
blood pressure are shown because they differ. No imputation assumption
is made.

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

Characteristics by complete-case inclusion. Means use available values
within each group.

## Descriptive results

The BMI groups below are used to describe the sample, while regression
retains continuous BMI. They are conventional adult screening
categories, with boundaries at 18.5, 25, and 30 ([National Heart, Lung,
and Blood Institute, n.d.](#ref-nhlbi-bmi)).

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

Complete-case characteristics by BMI group; SBP is systolic blood
pressure in mmHg.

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

Complete-case adjustment-variable distributions.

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

Observed BMI and systolic blood pressure among complete cases. Panel
scales differ because the units differ.

Show reproducible R code

``` r

ggplot(d, aes(BMI, BPSysAve)) +
  geom_point(alpha = 0.16, size = 1.2, color = "#276B80") +
  labs(x = "BMI (kg/m²)", y = "Observed systolic BP (mmHg)")
```

![](nhanes_analysis_files/figure-html/raw-association-1.png)

Unadjusted observed association. Transparency shows overlapping
participants; no causal interpretation is implied.

## Models and uncertainty

Both primary models use exactly the same complete cases:

\[ E(\_iX_i)=\_0+f(\_i)+ \_A_i+\_S_i+ \_R^T_i+ \_C^T_i+\_Y_i. \]

The linear model sets (f(b)=\_Bb). The spline model uses
`splines::ns(BMI, df = 3)`, specifying three basis coefficients and two
interior knots selected from empirical BMI quantiles; natural boundary
constraints make the fitted function linear beyond the boundary knots
([R Core Team, n.d.](#ref-r-splines)). Three degrees of freedom is a
prespecified, modest flexibility choice, not a search for a small
p-value. Age enters linearly in the primary models; a separate
sensitivity model allows a three-degree-of-freedom age spline.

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

AIC compares Gaussian likelihoods on the same records; smaller values
indicate better penalized in-sample fit, rather than demonstrated
predictive performance on new participants. The nested F-test compares
the linear and spline BMI terms under independent, constant-variance
errors. Since these assumptions are imperfect, HC3 sandwich covariance
is also used for the reported coefficient and curve intervals and for
joint Wald tests ([Zeileis and Lumley, n.d.](#ref-sandwich-hc3)). HC3
allows unequal residual variance and adjusts for leverage; it does not
recover the survey design or remove confounding. The asymptotic HC3
nonlinearity test jointly tests the two spline directions orthogonal to
a straight line; it does not equate an arbitrary spline coefficient with
curvature.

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

Models fitted to the same complete cases. Parameter counts include the
residual variance; delta AIC is relative to the smallest AIC among all
four models. The last two models are exploratory sensitivities.

The primary spline reduces AIC by just 0.24 and adds two mean-model
parameters. Its conventional nested F-test has F = 2.11 on 2 and 2729
degrees of freedom, p=0.121; the HC3 Wald p-value is 0.508. The evidence
does not justify a strong claim of a common nonlinear relationship.

Show reproducible R code

``` r

knitr::kable(fit$robust_tests, digits = c(0, 2, 0, 4))
```

| test              | chi_squared |  df | p_value |
|:------------------|------------:|----:|--------:|
| BMI nonlinearity  |        1.35 |   2 |  0.5082 |
| BMI spline by sex |       11.04 |   3 |  0.0115 |

HC3 joint Wald tests; these approximate tests do not account for the
original survey design.

The adjusted straight-line association is 0.138 mmHg per BMI unit (95%
HC3 interval 0.020 to 0.255). Multiplying that coefficient by five gives
0.69 mmHg per five-unit BMI difference, with interval 0.10 to 1.27. This
is a small adjusted average association relative to individual residual
variability, not a weight-change effect or a prediction for an
individual.

### Adjusted curves

For each plotted BMI, predictions replace all participants’ BMI with
that value, keep their other observed covariates, and average the fitted
means. This standardizes both models to the same observed case mix.
Confidence intervals use the averaged model-design vector and HC3
covariance, conditional on that case mix. They describe uncertainty in
an average fitted mean, not the spread of an individual’s future blood
pressure. The plot is restricted to the 1st–99th BMI percentiles to
avoid emphasizing sparse extremes; every observation is still used for
fitting.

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

Case-mix-standardized fitted systolic BP with pointwise 95% HC3
intervals. The same case mix is used for both models.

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

Standardized spline-model means and pointwise 95% HC3 intervals at
selected BMI values.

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

Primary spline residuals versus fitted means and a normal Q–Q plot.
Curvature, changing spread, and tail deviations challenge a simple
constant-variance normal-error interpretation.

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

Residual scale, influence, and leverage. Cook’s distance \>4/n is a
screening heuristic, not an automatic exclusion rule.

The spline’s residual standard deviation is 17.31 mmHg and its adjusted
(R^2) is 0.140, so most individual variation is unexplained. The Q–Q
plot has tail deviations; the scatterplot and influence summary also
motivate robust uncertainty and checking the stability of the fitted
shape.

Show reproducible R code

``` r

influence <- data.frame(BMI = d$BMI, Cook = cooks.distance(fit$models$spline))
ggplot(influence, aes(BMI, Cook)) +
  geom_point(alpha = 0.4, color = "#276B80", size = 1.3) +
  geom_hline(yintercept = 4 / nrow(d), linetype = "dashed", color = "#B6552F") +
  labs(x = "BMI (kg/m²)", y = "Cook's distance")
```

![](nhanes_analysis_files/figure-html/influence-plot-1.png)

Influence against BMI for the primary spline model. One extremely high
BMI has much greater influence than most observations.

### Influence and age specification

As a diagnostic sensitivity, the model is refitted after removing only
the participant with the largest Cook’s distance in the primary spline
model. The primary analysis retains that participant: this check is
data-driven, does not establish that the observation is erroneous, and
is not a new preferred model. Spline knots are recalculated in the
reduced cohort, as in the original fitting function.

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

Exploratory influence sensitivity. Positive AIC improvement favors
spline over linear within the stated sample; AIC values are not compared
across different samples.

The removed observation has BMI 81.25 and systolic BP 111 mmHg. Its
removal changes the spline’s AIC advantage from 0.24 to 5.26, and the
HC3 nonlinearity p-value from 0.508 to 0.060. The positive linear
association is more stable than the evidence about curvature. This
sensitivity cautions against describing a precise nonlinear
dose-response curve.

Allowing age to be nonlinear gives AIC 23431.48, compared with 23433.14
for linear age and spline BMI. The modest fit difference reinforces that
age specification is a limitation rather than establishing a single
correct adjustment model.

### Exploratory sex interaction

The interaction model gives each recorded sex its own
three-degree-of-freedom BMI curve, while sharing other coefficients. It
lowers AIC by 11.65 compared with the common spline. Its conventional
three-degree-of-freedom interaction F-test has p\<0.001; the joint HC3
Wald test has p=0.011. This is exploratory evidence of heterogeneity,
not confirmation after multiple testing. In particular, the primary
common curve could obscure sex-specific patterns.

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

Exploratory sex-specific curves with pointwise 95% HC3 intervals. Age,
race/ethnicity, smoking, and cycle are standardized to the same overall
complete-case distribution.

## Interpretation and limitations

In this deduplicated educational cohort, higher BMI has a small positive
adjusted straight-line association with systolic blood pressure. The
prespecified common spline provides little primary evidence of
improvement. Exploratory interaction results and influence sensitivity
suggest that a single curve is an incomplete description and that its
curvature is uncertain.

The cross-sectional measurements cannot establish temporal order or a
weight-loss effect. Blood-pressure medication, diet, kidney disease,
physical activity, socioeconomic conditions, and other omitted variables
may affect both BMI and blood pressure. Treatment can lower observed
blood pressure even among people at higher underlying risk. Age
top-coding, coarse race/ethnicity categories, and binary recorded sex
limit adjustment. The small lowest-BMI group and sparse upper tail limit
curve precision. Complete-case selection may introduce bias. All model
comparisons are in-sample; no external predictive validity is
demonstrated. Most fundamentally, removing resampling duplicates and
omitting the original survey design means these results and intervals
must remain descriptions of a teaching dataset.

## Reproduce this article and AI disclosure

The analysis is deterministic and uses
[`prepare_nhanes()`](https://elnchen.github.io/finalproject/reference/prepare_nhanes.md),
[`fit_nhanes_models()`](https://elnchen.github.io/finalproject/reference/fit_nhanes_models.md),
and
[`predict_nhanes()`](https://elnchen.github.io/finalproject/reference/predict_nhanes.md)
from this package. Expanding the code panels shows every table and
figure calculation. All reported numerical results are generated at
rendering time, with no hand-entered estimates. Unit tests check
participant deduplication, the smoking skip pattern, common model
samples, the nonlinearity and interaction test dimensions, and
prediction consistency with the stored spline basis.

OpenAI Codex provided substantial assistance with analysis design,
implementation, testing, literature lookup, interpretation, and article
drafting. This statement does not claim independent student
verification. The [AI assistance
record](https://elnchen.github.io/finalproject/articles/ai-disclosure.md)
describes the assistance and the review still needed before submission.

Show reproducible R code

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
    [1] ggplot2_3.5.2      finalproject_0.1.0

    loaded via a namespace (and not attached):
     [1] vctrs_0.6.5        cli_3.6.5          knitr_1.48         rlang_1.1.6
     [5] xfun_0.47          generics_0.1.3     jsonlite_2.0.0     labeling_0.4.3
     [9] glue_1.8.0         htmltools_0.5.8.1  scales_1.4.0       fansi_1.0.6
    [13] rmarkdown_2.28     grid_4.3.2         evaluate_1.0.5     tibble_3.2.1
    [17] fastmap_1.2.0      yaml_2.3.10        lifecycle_1.0.4    compiler_4.3.2
    [21] dplyr_1.1.4        RColorBrewer_1.1-3 pkgconfig_2.0.3    farver_2.1.2
    [25] digest_0.6.35      R6_2.6.1           tidyselect_1.2.1   utf8_1.2.4
    [29] splines_4.3.2      pillar_1.9.0       magrittr_2.0.3     withr_3.0.2
    [33] tools_4.3.2        gtable_0.3.6      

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
