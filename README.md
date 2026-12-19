# finalproject

**BST260 Final Project | Yufei Chen**

This project examines BMI and systolic blood pressure in NHANES and reported drinking-water outbreak sizes in CDC data. It compares simple and more flexible regression models.

The reports below describe data sources, descriptive statistics, model comparisons, and limitations.

## BMI and blood pressure

The first analysis asks whether a spline describes the BMI–blood pressure association better than a straight line among adults aged 40+. [Neter et al.](https://doi.org/10.1161/01.HYP.0000094221.86888.AE) provide the clinical background.

Among 2,742 complete cases, the adjusted linear association was 0.138 mmHg per BMI unit (95% HC3 CI 0.020–0.255). The spline improved AIC by only 0.24. These unweighted teaching-sample estimates do not represent the U.S. population.

![Adjusted BMI curves with pointwise uncertainty intervals](man/figures/nhanes-overview.png)

[Read the NHANES analysis](https://elnchen.github.io/finalproject/articles/nhanes_analysis.html)

## Water systems and outbreak size

The second analysis compares illness counts between community and individual/private drinking-water systems, motivated by [CDC surveillance](https://www.cdc.gov/mmwr/volumes/73/ss/ss7301a1.htm).

Among 782 outbreaks, negative binomial regression fit better than Poisson. Its adjusted community/private count ratio was 1.26 (model-based 95% CI 0.87–1.83), but poor residual fit and sensitivity to etiology adjustment limit interpretation.

![Distribution of reported outbreak sizes by water system on a logarithmic scale](man/figures/waterborne-overview.png)

[Read the waterborne analysis](https://elnchen.github.io/finalproject/articles/waterborne_analysis.html)

## Reproduce the analyses

With R 4.3+, Quarto, and the packages listed in DESCRIPTION, run these commands from the repository root:

```sh
Rscript reproduce.R
Rscript build-site.R
```

The first command runs the tests and creates the home-page figures. The second rebuilds the reports and website in `docs/`. Both analyses use bundled data; source details and exclusions are described in the reports.

[Proposal](https://elnchen.github.io/finalproject/articles/proposal.html) · [R reference](https://elnchen.github.io/finalproject/reference/index.html) · [Source](https://github.com/elnchen/finalproject)
