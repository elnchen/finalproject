# Water systems and the size of reported drinking water outbreaks

## Abstract

**Question:** Among reported drinking water outbreaks, how does illness
count vary between community and individual/private water systems, and
how do Poisson and negative binomial working models compare?
**Methods:** The CDC snapshot contained 66,713 reports across
transmission modes. Restricting to unambiguous drinking water exposure,
the two specified system categories, and known U.S. state regions
yielded 782 outbreaks from 1971–2023. Models adjusted for geographic
region and calendar period. **Results:** Poisson Pearson dispersion was
31,146.2, versus 13.0 for negative binomial regression. Negative
binomial AIC was 7,693.3, versus 3,296,758.2 for Poisson. The negative
binomial community-versus-individual/private coefficient ratio was 1.26
(model-based 95% CI 0.87–1.83). Removing the largest outbreak gave 1.34;
adding recorded etiology gave 7.30. **Conclusion:** Negative binomial
regression substantially improved fit over Poisson but retained poor
residual fit. The system contrast depended strongly on model
specification; these working-model results do not establish a population
illness risk or a causal effect.

## Question and data provenance

The proposal specifies one observation per outbreak, water system type
as the exposure, and reported illnesses as a count outcome. It selects
region and calendar period for adjustment and etiology for a secondary
analysis. The comparison concerns **sizes of detected, investigated,
reported outbreaks**. There is no count of exposed people, customers
served, water systems at risk, or unreported outbreaks, so there is no
incidence denominator or population risk comparison.

The unchanged `data/waterborne.rda` file comes from the course template.
Its data documentation identifies the CDC endpoint
`https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`. The file’s
original download date is not recorded; analysis uses this bundled
snapshot rather than a fresh download. CDC provides public NORS data,
with reports reviewed by CDC and voluntarily submitted by health
departments ([Centers for Disease Control and Prevention,
n.d.-b](#ref-cdc-nors-data)). The [reproduction
article](https://elnchen.github.io/finalproject/articles/reproducibility.md)
records the input checksum and software environment.

CDC defines a waterborne outbreak as at least two similar illnesses
sharing a water exposure. Community systems serve year-round residents;
individual/private systems are small systems with fewer connections or
persons served. Historical waterborne surveillance began in 1971;
web-based NORS started in 2009 ([Kunz et al. 2024](#ref-kunz2024)). The
system label alone does not locate contamination: for example, drinking
water can supply a building whose internal plumbing is implicated
([Centers for Disease Control and Prevention,
n.d.-a](#ref-cdc-beam-faq)).

## Data preparation and exclusions

[`clean_waterborne()`](https://elnchen.github.io/finalproject/reference/clean_waterborne.md)
converts the ragged list to a rectangular data frame, keeping absent
fields missing. Counts and dates are parsed explicitly; negative,
noninteger and nonnumeric illness entries are flagged as invalid rather
than converted to zero. A valid year and month produce a `Date` on day 1
of that month **only as a month-level coordinate**; the actual onset day
is unavailable. Missing months remain missing and are not required for
the year/period models. This snapshot has no incomplete month
coordinates among the candidate two-system drinking water reports.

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

Sequential exclusions: each row applies to the records retained in the
previous row.

The file name is broader than the proposed analysis: most records are
foodborne, person-to-person, or other transmission modes. `primary_mode`
must equal `Water`, and `water_exposure` must equal `Drinking water`.
Mixed exposures are excluded, including
`Drinking water;Other/Environmental water`. The two water types must
match `Community` or `Individual/Private` exactly. Reports with multiple
systems, recreational venues, bottled water, other public systems,
unknown systems, or absent system type do not enter this contrast. The
464 excluded drinking-water system records include one absent label and
several multivalued labels; none are arbitrarily assigned to a target
system.

The ten geographic exclusions are nine Puerto Rico reports and one
Virgin Islands report. Region is mapped from
[`datasets::state.region`](https://rdrr.io/r/datasets/state.html); its
historical `North Central` label is renamed `Midwest`. District of
Columbia is mapped to South if present. No state is assigned by
proximity or guesswork. The remaining models have identical complete
observations for system, illness count, year and region.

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

Missingness/invalidity among the 792 reports with a single target
system, before geographic exclusion. Unknown recorded etiologies are
included in the etiology row. These columns are descriptive, not
additional sequential exclusions.

Calendar period uses 1971–1989, 1990–2008, and 2009 onwards (through
2023 in this snapshot). The 2009 boundary reflects the
reporting-platform change; dividing the earlier era avoids imposing one
constant pre-NORS level over nearly four decades. These broad categories
stabilize an exposure with few private-system reports per year. The 1990
boundary is a pragmatic modeling choice, not a documented surveillance
intervention. Broad periods cannot remove all temporal differences or
reporting changes.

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

Reported outbreak sizes by water system. Counts refer only to eligible
reports.

There are 670 community reports and 112 individual/private reports. The
mean is much larger than the median, particularly in community systems.
The 403,000-illness Wisconsin outbreak in 1993 alone accounts for 78.9%
of illnesses in the analysis sample. This recorded count is retained in
the primary analysis and examined in sensitivity analysis; it is not
silently treated as a data-entry error.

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

Left: outbreak sizes on a logarithmic scale; each box summarizes
observed reports. Right: numbers of eligible reports by year, which
reflect surveillance and reporting as well as outbreaks.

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

Counts in each system × region × period cell, showing the overlap
available for adjustment.

All 24 cells contain at least one report, but only one
individual/private outbreak is in the West after 2008.
Individual/private reports are sparse relative to community reports,
which limits precision and makes flexible interactions difficult to
support. A count of reports in a state or year is not the number of all
outbreaks that actually occurred.

## Models and comparison

The primary working models use

``` math
\log(\mu_i) = \alpha + \beta\,1(\text{community}_i)
  + \boldsymbol\gamma^\mathsf{T}\text{period}_i
  + \boldsymbol\delta^\mathsf{T}\text{region}_i.
```

Poisson regression assumes $`\operatorname{Var}(Y_i)=\mu_i`$. Negative
binomial regression instead uses
$`\operatorname{Var}(Y_i)=\mu_i+\mu_i^2/\theta`$. There is no offset
because the outcome is the size of one reported outbreak, not events per
person-time. Individual/private is the reference system; Northeast and
1971–1989 are the reference region and period. Both models use exactly
the same 782 rows.

Code

``` r

table_out(fits$comparison)
```

| model | n | AIC | pearson_dispersion | mean_count_ratio | lower_95 | upper_95 |
|:---|---:|---:|---:|---:|---:|---:|
| Poisson | 782 | 3296758.19 | 31146.16 | 59.87 | 57.44 | 62.39 |
| Negative binomial | 782 | 7693.34 | 12.96 | 1.26 | 0.87 | 1.83 |

Adjusted working-model comparison. The coefficient ratio is exp(beta),
community versus individual/private. Intervals are conventional
model-based Wald intervals and require the fitted likelihood to be
adequate.

The huge Poisson dispersion (31,146.2) contradicts its conditional
equal-mean-and-variance assumption. Its coefficient ratio, 59.87, and
very narrow interval should not be used as reliable evidence of an
association. Negative binomial regression has much lower AIC on the
identical sample and allows substantial heterogeneity ($`\hat\theta=`$
0.313). Its community coefficient ratio is 1.26 (95% CI 0.87–1.83),
which includes 1 under the model. Nevertheless, Pearson dispersion
remains 12.96: improved relative fit is not adequate absolute fit.

Default negative binomial IRLS initialization diverged with the
exceptionally large counts. The reusable function first maximizes the
same negative binomial likelihood with BFGS, then supplies those
coefficients and dispersion to
[`MASS::glm.nb()`](https://rdrr.io/pkg/MASS/man/glm.nb.html). The latter
converges cleanly; the two log-likelihoods agree to 1.7e-10. This is an
initialization safeguard, not a different model or a reason to remove
the largest report.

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

Negative binomial diagnostics: residual heterogeneity and a large
influential report remain. Logarithmic x-axes keep smaller fitted values
visible.

Code

``` r

par(oldpar)
```

Neither ordinary distribution enforces the observed outbreak definition:
both permit zero or one illness, while eligible reports all have at
least two. The fitted negative binomial assigns on average 25.2%
probability to counts below two. Thus $`\exp(\beta)`$ is a **coefficient
ratio from an untruncated working model**, not an exact ratio of
expectations conditional on $`Y\ge2`$. A truncated count likelihood,
more detailed temporal/etiologic structure, and inference robust to
remaining heterogeneity would be useful extensions before treating its
intervals as definitive. The current proposal’s model comparison exposes
this limitation rather than resolving it.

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

Adjusted negative binomial fits after removing extreme sizes. All ties
at the maximum are removed together; only values strictly above the
type-7 empirical 99th percentile are removed in the last row. AIC values
across different samples should not be compared.

Removing the single 403,000 report changes the coefficient ratio from
1.26 to 1.34 (95% CI 0.98–1.85). The 99th percentile is 3,419 illnesses;
this restriction removes 8 reports and gives 1.24 (0.91–1.68). Repeated
outbreak sizes are handled together by the threshold, rather than
selecting the first row of a tied size. Remaining dispersion exceeds
five in both restricted samples, so extreme reports explain only part of
the model’s lack of fit.

Recorded etiology is grouped into any `Legionella` mentioned, other
reported etiologies, and unknown/not reported. Mixed-etiology reports
remain one outbreak. This coarse grouping keeps small organism
categories from producing many sparse model cells; it is an analyst
classification, not a claim that all organisms in a group share a
mechanism.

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

Recorded etiology composition and the secondary model. The secondary fit
uses the same outbreaks as the primary fit.

`Legionella` is mentioned in 317 community reports and 15
individual/private reports. Adding the three-level etiology group
changes the negative binomial system coefficient ratio to 7.30 (95% CI
5.14–10.36) and AIC to 7,409.5. That substantial movement shows that a
single system contrast cannot summarize the data independently of
etiologic composition. Etiology may reflect system-specific mechanisms
as well as confounding and investigation practices; this adjustment
therefore changes the question and is not automatically a better causal
model. The residual dispersion of 9.9 still indicates important
unexplained heterogeneity.

## Interpretation and limitations

Negative binomial regression fits these highly variable reported sizes
better than Poisson regression, but both are imperfect descriptions. The
primary negative binomial contrast includes the null under conventional
assumptions; it should not be interpreted as equivalence. Extreme-size
restrictions modestly shift the contrast, while etiology adjustment
shifts it substantially. The data support a conclusion about the limits
of a simple count model more strongly than a single robust claim about
water systems.

Voluntary reporting, variable investigation capacity, unrecognized
outbreaks and changing surveillance affect which reports are observed;
CDC cautions against using NORS to estimate the actual occurrence of all
outbreaks ([Centers for Disease Control and Prevention,
n.d.-b](#ref-cdc-nors-data)). The downloaded fields are only a subset of
investigation information, and historical reports can be revised
([Centers for Disease Control and Prevention,
n.d.-a](#ref-cdc-beam-faq)). CDC also distinguishes biofilm-related and
enteric outbreak patterns, consistent with the heterogeneity seen here
([Kunz et al. 2024](#ref-kunz2024)). Selection into reporting, residual
temporal/geographic confounding, sparse private-system cells,
missing/unknown etiologies, different populations served, within-state
dependence and the untruncated likelihood all limit inference. There is
no evidence here that changing a water system would change an
individual’s illness risk.

## Reproducibility and authorship

All tables, figures and inline numerical findings above are generated
from the bundled data by the displayed R code. The four exported helper
functions are documented and tested for ragged records, missing fields,
invalid counts, exact cohort restrictions, dates, period boundaries and
converged model fitting. [Reproduction
instructions](https://elnchen.github.io/finalproject/articles/reproducibility.md)
describe package installation and site generation.

This article and its code received substantial AI assistance. See the
[complete AI disclosure and review
status](https://elnchen.github.io/finalproject/articles/ai-disclosure.md).
Student verification, interpretation and any required teaching-team
clarification remain outstanding; this article does not claim that
review has occurred.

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
