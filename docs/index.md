# finalproject

This BST260 project examines BMI and blood pressure in NHANES and the
size of CDC-reported drinking-water outbreaks. The reports include data
preparation, descriptive statistics, model comparisons, and limitations.

## BMI and blood pressure

Among 2,742 complete cases aged 40+, higher BMI was associated with
slightly higher systolic blood pressure: 0.138 mmHg per BMI unit (95%
HC3 CI 0.020–0.255). A natural spline added little improvement in model
fit.

These are unweighted estimates from a deduplicated teaching sample.

![Adjusted BMI curves with pointwise uncertainty
intervals](reference/figures/nhanes-overview.png)

Adjusted BMI curves with pointwise uncertainty intervals

[Read the NHANES
analysis](https://elnchen.github.io/finalproject/articles/nhanes_analysis.html)

## Water systems and outbreak size

Among 782 reported drinking-water outbreaks, negative binomial
regression fit better than Poisson. The adjusted community/private count
ratio was 1.26 (model-based 95% CI 0.87–1.83).

The estimate changed substantially after etiology adjustment, and
residual fit remained poor. These results compare reported outbreak
sizes, not population illness risks.

![Distribution of reported outbreak sizes by water system on a
logarithmic scale](reference/figures/waterborne-overview.png)

Distribution of reported outbreak sizes by water system on a logarithmic
scale

[Read the waterborne
analysis](https://elnchen.github.io/finalproject/articles/waterborne_analysis.html)

## Reproduce the analyses

With R 4.3+, Quarto, and the packages listed in DESCRIPTION, run these
commands from the repository root:

``` sh
Rscript reproduce.R
Rscript build-site.R
```

The first command runs the tests and creates the home-page figures. The
second rebuilds the reports and website in `docs/`. Both analyses use
bundled data; source details and exclusions are described in the
reports.

[Proposal](https://elnchen.github.io/finalproject/articles/proposal.html)
· [R
reference](https://elnchen.github.io/finalproject/reference/index.html)
· [Source](https://github.com/elnchen/finalproject)
