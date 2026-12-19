# Water systems and the size of reported drinking water outbreaks

## Abstract

This analysis compares illness counts in reported drinking water
outbreaks involving community and individual/private systems. It
includes 782 outbreaks from 1971–2023, adjusting for region and period.

Negative binomial regression fit better than Poisson regression: AIC was
7,693.3 versus 3,296,758.2. Its community/private coefficient ratio was
1.26 (95% CI 0.87–1.83).

Residual dispersion remained high, and adding etiology changed the ratio
to 7.30. These results describe reported outbreak sizes; they do not
estimate population illness risk or a causal effect.

## Question and data provenance

The question is whether reported outbreak size differs by water system
type. Each observation is one outbreak, the exposure is system type, and
the outcome is the number of illnesses. Region and period are adjustment
variables.

The unchanged `data/waterborne.rda` comes from the course template. Its
documentation lists
`https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json` as the source.
The original download date is unknown; no fresh data were downloaded.

NORS reports are voluntarily submitted by health departments and
reviewed by CDC ([Centers for Disease Control and Prevention,
n.d.-b](#ref-cdc-nors-data)). An outbreak involves at least two similar
illnesses sharing a water exposure ([Kunz et al. 2024](#ref-kunz2024)).

Community systems serve year-round residents; individual/private systems
serve fewer people. The system label does not identify where
contamination occurred: building plumbing may be involved ([Kunz et al.
2024](#ref-kunz2024); [Centers for Disease Control and Prevention,
n.d.-a](#ref-cdc-beam-faq)).

## Data preparation and exclusions

[`clean_waterborne()`](https://elnchen.github.io/finalproject/reference/clean_waterborne.md)
converts the list to a data frame, preserving missing fields. Negative,
noninteger and nonnumeric illness counts are flagged as invalid.

Dates use day 1 as a month-level coordinate, since onset day is
unavailable. Missing months remain missing and are not needed for the
models; all candidate reports have a valid year and month.

Code

``` r

table_out(cohort$flow, digits = 0)
```

| stage                                   | retained | excluded_at_stage |
|:----------------------------------------|---------:|------------------:|
| All records                             |    66713 |                 0 |
| Primary mode exactly Water              |     3106 |             63607 |
| Exposure exactly Drinking water         |     1256 |              1850 |
| Single target water system              |      792 |               464 |
| Known state region                      |      782 |                10 |
| Valid year since 1971                   |      782 |                 0 |
| Observed positive integer illness count |      782 |                 0 |

Sequential exclusions from the bundled snapshot.

Most of the 66,713 records concern other transmission modes. Inclusion
requires exact labels: `Water`, `Drinking water`, and either `Community`
or `Individual/Private`.

Mixed exposures are excluded. The 464 drinking-water records outside the
two target systems include other systems, unknown or multiple labels,
and one absent label.

Ten reports lack a state region: nine from Puerto Rico and one from the
Virgin Islands. Regions use
[`datasets::state.region`](https://rdrr.io/r/datasets/state.html), with
`North Central` renamed `Midwest`; District of Columbia maps to South if
present.

Retained reports have positive integer counts and complete system, year
and region. Unknown etiologies remain a separate category in the
secondary model.

Code

``` r

table_out(cohort$candidate_missingness, digits = 0)
```

| field            | missing_or_invalid |
|:-----------------|-------------------:|
| state region     |                 10 |
| year             |                  0 |
| illnesses        |                  0 |
| etiology         |                126 |
| month coordinate |                  0 |

Missing or invalid fields among 792 target-system reports, before
geographic exclusion. Etiology includes Unknown; counts may overlap.

The models use 1971–1989, 1990–2008, and 2009–2023. NORS began in 2009
([Kunz et al. 2024](#ref-kunz2024)). The 1990 split is a modeling choice
to divide the earlier era, not a surveillance change. Broad periods
accommodate sparse private-system reports.

## Descriptive findings

Code

``` r

description <- do.call(rbind, lapply(levels(outbreaks$water_type), function(system) {
  y <- outbreaks$illnesses[outbreaks$water_type == system]
  data.frame(system = system, outbreaks = length(y), illnesses = sum(y),
    mean = mean(y), median = median(y), IQR = stats::IQR(y), maximum = max(y))
}))
table_out(description)
```

| system             | outbreaks | illnesses |   mean | median |   IQR | maximum |
|:-------------------|----------:|----------:|-------:|-------:|------:|--------:|
| Individual/Private |       112 |      2260 |  20.18 |    5.5 | 12.25 |     693 |
| Community          |       670 |    508304 | 758.66 |    7.0 | 37.50 |  403000 |

Illness counts among eligible outbreaks, by system.

Means exceed medians, especially in community systems. The 1993
Wisconsin outbreak, with 403,000 illnesses, accounts for 78.9% of the
sample’s illnesses. It remains in the primary analysis.

Code

``` r

oldpar <- par(mfrow = c(1, 2), mar = c(5, 4.5, 1, 1))
boxplot(illnesses ~ water_type, data = outbreaks, log = "y", col = c("#92c5de", "#2166ac"),
        names = c("Individual/private", "Community"), xlab = "Water system",
        ylab = "Reported illnesses per outbreak (log scale)")
annual <- as.data.frame(table(year = factor(outbreaks$year,
  levels = seq(min_year, max_year)), system = outbreaks$water_type))
yr <- as.numeric(as.character(annual$year))
ylim <- range(c(0, annual$Freq))
plot(NA, xlim = c(min_year, max_year), ylim = ylim,
     xlab = "Year", ylab = "Number of eligible reported outbreaks")
for (i in seq_along(levels(outbreaks$water_type))) {
  selected <- annual$system == levels(outbreaks$water_type)[i]
  lines(yr[selected], annual$Freq[selected], col = c("#67a9cf", "#2166ac")[i],
        lwd = 2, lty = i)
}
abline(v = 2009, col = "grey50", lty = 3)
legend("topleft", c("Individual/private", "Community", "NORS begins"),
       col = c("#67a9cf", "#2166ac", "grey50"), lty = c(1, 2, 3), bty = "n", cex = .8)
```

![](waterborne_analysis_files/figure-html/size-and-time-1.png)

Outbreak sizes (left, log scale) and eligible reports by year (right).
Annual counts reflect reporting as well as outbreaks.

Code

``` r

par(oldpar)
```

Code

``` r

cell_counts <- as.data.frame(xtabs(~ region + period + water_type, data = outbreaks))
names(cell_counts)[4] <- "reported_outbreaks"
table_out(cell_counts, digits = 0)
```

| region    | period       | water_type         | reported_outbreaks |
|:----------|:-------------|:-------------------|-------------------:|
| Northeast | 1971-1989    | Individual/Private |                  8 |
| Midwest   | 1971-1989    | Individual/Private |                  6 |
| South     | 1971-1989    | Individual/Private |                 13 |
| West      | 1971-1989    | Individual/Private |                  7 |
| Northeast | 1990-2008    | Individual/Private |                  6 |
| Midwest   | 1990-2008    | Individual/Private |                  7 |
| South     | 1990-2008    | Individual/Private |                 23 |
| West      | 1990-2008    | Individual/Private |                  7 |
| Northeast | 2009 onwards | Individual/Private |                 11 |
| Midwest   | 2009 onwards | Individual/Private |                  8 |
| South     | 2009 onwards | Individual/Private |                 15 |
| West      | 2009 onwards | Individual/Private |                  1 |
| Northeast | 1971-1989    | Community          |                 61 |
| Midwest   | 1971-1989    | Community          |                 20 |
| South     | 1971-1989    | Community          |                 48 |
| West      | 1971-1989    | Community          |                 97 |
| Northeast | 1990-2008    | Community          |                 38 |
| Midwest   | 1990-2008    | Community          |                 30 |
| South     | 1990-2008    | Community          |                 29 |
| West      | 1990-2008    | Community          |                 20 |
| Northeast | 2009 onwards | Community          |                 55 |
| Midwest   | 2009 onwards | Community          |                 99 |
| South     | 2009 onwards | Community          |                142 |
| West      | 2009 onwards | Community          |                 31 |

Reported outbreaks by system, region and period.

All 24 cells contain reports, but the West has only one
individual/private report after 2008. Sparse private-system cells limit
precision and support for interactions.

## Models and comparison

The primary working models use

``` math
\log(\mu_i) = \alpha + \beta\,1(\text{community}_i)
  + \boldsymbol\gamma^\mathsf{T}\text{period}_i
  + \boldsymbol\delta^\mathsf{T}\text{region}_i.
```

Poisson regression assumes $`\operatorname{Var}(Y_i)=\mu_i`$. Negative
binomial regression allows extra variation:
$`\operatorname{Var}(Y_i)=\mu_i+\mu_i^2/\theta`$.

Both models use the same 782 outbreaks, with individual/private,
Northeast and 1971–1989 as references. There is no offset: the outcome
is illnesses per outbreak, with no exposed-population denominator.

Code

``` r

table_out(fits$comparison)
```

| model | n | AIC | pearson_dispersion | mean_count_ratio | lower_95 | upper_95 |
|:---|---:|---:|---:|---:|---:|---:|
| Poisson | 782 | 3296758.19 | 31146.16 | 59.87 | 57.44 | 62.39 |
| Negative binomial | 782 | 7693.34 | 12.96 | 1.26 | 0.87 | 1.83 |

Adjusted models. exp(beta) compares community with individual/private
systems. Wald intervals assume adequate model fit.

Poisson dispersion is 31,146.2, far above 1. Its variance assumption is
untenable, so the ratio of 59.87 and its narrow interval are unreliable.

Negative binomial regression has lower AIC and $`\hat\theta=`$ 0.313.
Its ratio is 1.26 (95% CI 0.87–1.83), but dispersion remains 12.96.

Large counts caused the default negative binomial fit to diverge. Direct
likelihood optimization supplies starting values to
[`MASS::glm.nb()`](https://rdrr.io/pkg/MASS/man/glm.nb.html), which then
converges to the same likelihood.

Code

``` r

model_nb <- fits$negative_binomial
mu <- fitted(model_nb)
rp <- residuals(model_nb, type = "pearson")
influence <- cooks.distance(model_nb)
oldpar <- par(mfrow = c(1, 2), mar = c(4.5, 4.5, 1, 1))
plot(mu, rp, log = "x", pch = 16, col = grDevices::adjustcolor("#2166ac", .45),
     xlab = "Fitted illness count (log scale)", ylab = "Pearson residual")
abline(h = 0, col = "grey50", lty = 2)
plot(mu, influence, log = "x", pch = 16,
     col = grDevices::adjustcolor("#b2182b", .45),
     xlab = "Fitted illness count (log scale)", ylab = "Cook's distance")
text(mu[which.max(influence)], max(influence), "1993 Wisconsin", pos = 2, cex = .7)
```

![](waterborne_analysis_files/figure-html/diagnostics-1.png)

Negative binomial residuals and Cook’s distances. The Wisconsin outbreak
remains influential.

Code

``` r

par(oldpar)
```

Both distributions allow counts below two, although all included
outbreaks have at least two illnesses. The negative binomial fit assigns
an average 25.2% probability below two.

Thus $`\exp(\beta)`$ is a coefficient ratio from an untruncated working
model, not an exact ratio of means conditional on $`Y\ge2`$. This
mismatch and the residual variation limit confidence in its intervals.

## Sensitivity analyses

Code

``` r

table_out(sensitivity)
```

| analysis | removed | size_cutoff | model | n | AIC | pearson_dispersion | mean_count_ratio | lower_95 | upper_95 |
|:---|---:|---:|:---|---:|---:|---:|---:|---:|---:|
| All eligible outbreaks | 0 | Inf | Negative binomial | 782 | 7693.34 | 12.96 | 1.26 | 0.87 | 1.83 |
| Remove all maximum-size outbreaks | 1 | 403000 | Negative binomial | 781 | 7309.47 | 5.43 | 1.34 | 0.98 | 1.85 |
| Remove above 99th percentile | 8 | 3419 | Negative binomial | 774 | 7045.60 | 5.44 | 1.24 | 0.91 | 1.68 |

Negative binomial sensitivity to extreme sizes. Maximum ties are removed
together; the last row removes values above the type-7 99th percentile.
Do not compare AIC across samples.

Removing the 403,000-illness outbreak gives a ratio of 1.34 (95% CI
0.98–1.85).

Removing 8 reports above 3,419 illnesses gives 1.24 (0.91–1.68).
Dispersion remains above five in both subsets.

The secondary analysis groups recorded etiology as any `Legionella`
mentioned, other reported causes, or unknown/not reported. Mixed causes
remain one outbreak. Broad groups avoid many sparse organism categories.

CDC distinguishes biofilm-related and enteric outbreak patterns ([Kunz
et al. 2024](#ref-kunz2024)), supporting a separate look at etiologic
composition.

Code

``` r

etiology_table <- as.data.frame(xtabs(~ water_type + etiology_group, data = outbreaks))
names(etiology_table)[3] <- "reported_outbreaks"
table_out(etiology_table, digits = 0)
```

| water_type         | etiology_group       | reported_outbreaks |
|:-------------------|:---------------------|-------------------:|
| Individual/Private | Other reported       |                 70 |
| Community          | Other reported       |                259 |
| Individual/Private | Legionella reported  |                 15 |
| Community          | Legionella reported  |                317 |
| Individual/Private | Unknown/not reported |                 27 |
| Community          | Unknown/not reported |                 94 |

Code

``` r

table_out(secondary$comparison)
```

| model | n | AIC | pearson_dispersion | mean_count_ratio | lower_95 | upper_95 |
|:---|---:|---:|---:|---:|---:|---:|
| Poisson | 782 | 3084593.30 | 18123.50 | 73.04 | 70.08 | 76.12 |
| Negative binomial | 782 | 7409.46 | 9.93 | 7.30 | 5.14 | 10.36 |

Recorded etiologies and models adding etiology, using the same
outbreaks.

Adding etiology changes the ratio to 7.30 (95% CI 5.14–10.36), with
dispersion 9.9. The system comparison depends strongly on etiologic
composition.

Etiology may reflect system-specific mechanisms, confounding or
investigation practices. Adjusting for it changes the comparison and
does not necessarily produce a better causal estimate.

## Interpretation and limitations

Negative binomial regression improves on Poisson regression but still
fits poorly. Its primary interval includes 1; this does not establish
equivalence.

Extreme-size exclusions change the estimate modestly, while etiology
adjustment changes it substantially.

Voluntary reporting and differences in investigation capacity affect
which outbreaks are observed. NORS cannot estimate the actual occurrence
of all outbreaks ([Centers for Disease Control and Prevention,
n.d.-b](#ref-cdc-nors-data)).

Downloaded fields are incomplete, and reports can be revised ([Centers
for Disease Control and Prevention, n.d.-a](#ref-cdc-beam-faq)).

Broad periods and regions leave residual confounding; reports within
states may also be correlated. Sparse private-system cells, unknown
etiologies and different populations served further limit the
comparison.

Without counts of exposed people or systems at risk, these data cannot
establish incidence, individual illness risk, or the effect of changing
a water system.

## References

Centers for Disease Control and Prevention. n.d.-a. “BEAM Frequently
Asked Questions.” Accessed December 18, 2026.
<https://www.cdc.gov/beam/faq/>.

Centers for Disease Control and Prevention. n.d.-b. “NORS Data.”
Accessed December 18, 2026. <https://www.cdc.gov/nors/data/>.

Kunz, Jasen M., Hannah Lawinger, Shanna Miko, et al. 2024. “Surveillance
of Waterborne Disease Outbreaks Associated with Drinking Water—United
States, 2015–2020.” *MMWR Surveillance Summaries* 73 (1): 1–23.
<https://doi.org/10.15585/mmwr.ss7301a1>.
