# finalproject

**Two public health datasets. Two questions about model choice.**

How is BMI related to systolic blood pressure among adults aged 40 and
older? How does drinking-water system type relate to the size of a
reported disease outbreak? This BST260 project uses NHANES teaching data
and a CDC outbreak surveillance snapshot to explore these questions with
descriptive summaries, visualizations, and reproducible statistical
models. Each analysis explains where the data came from, which records
were included, what the models suggest, and where the conclusions are
uncertain.

**Review status:** This is a substantial AI-assisted draft. Read the [AI
disclosure](https://elnchen.github.io/finalproject/articles/ai-disclosure.html)
and [review
checklist](https://elnchen.github.io/finalproject/REVIEW_BEFORE_SUBMISSION.md)
before using it for a course submission. Student review and
teaching-team acceptance of this assistance are not claimed.

## BMI and blood pressure

Among **2,742 unique participants aged 40+** with complete analysis
variables, the adjusted linear association is **0.138 mmHg higher
systolic blood pressure per BMI unit** (HC3 95% interval 0.020–0.255). A
three-degree-of-freedom natural spline offers little improvement in AIC
over the linear BMI model. Exploratory sex interactions and influential
observations show why one fitted curve is only a partial description of
the data. These unweighted teaching-sample results are observational
associations.

![Adjusted BMI curves with pointwise uncertainty
intervals](reference/figures/nhanes-overview.png)

Adjusted BMI curves with pointwise uncertainty intervals

[Read the NHANES analysis
→](https://elnchen.github.io/finalproject/articles/nhanes_analysis.html)

## Water systems and outbreak size

The CDC file mixes several transmission modes. Restricting it to **782
reported drinking-water outbreaks** with a single community or
individual/private system and known state region creates the comparison
used here. Illness counts vary enormously: one outbreak reports 403,000
illnesses. Poisson regression is severely overdispersed.
Negative-binomial regression fits better, but still has important
diagnostic limitations; its adjusted community/private mean-count ratio
is **1.26** (model-based 95% interval 0.87–1.83). Conditioning
additionally on recorded etiology changes the comparison substantially,
so the evidence does not support a simple, stable claim about system
type. These are outbreak-size comparisons, not population incidence or
causal effects.

![Distribution of reported outbreak sizes by water system on a
logarithmic scale](reference/figures/waterborne-overview.png)

Distribution of reported outbreak sizes by water system on a logarithmic
scale

[Read the waterborne analysis
→](https://elnchen.github.io/finalproject/articles/waterborne_analysis.html)

## Explore and reproduce

- [Original proposal and motivating
  references](https://elnchen.github.io/finalproject/articles/proposal.html)
- [Data provenance, computing environment and reproduction
  instructions](https://elnchen.github.io/finalproject/articles/reproducibility.html)
- [R function and data
  reference](https://elnchen.github.io/finalproject/reference/index.html)
- [Source code](https://github.com/elnchen/finalproject) and
  [Issues](https://github.com/elnchen/finalproject/issues)

From the repository root, run `Rscript reproduce.R` to regenerate
results and figures, then `Rscript build-site.R` to rebuild the pkgdown
site in `docs/`. Dependencies are listed in DESCRIPTION. The analyses
use frozen inputs and report exclusions, uncertainty, diagnostics, and
sensitivity analyses.

The BMI question is motivated by [Neter et al.’s weight-reduction
meta-analysis](https://doi.org/10.1161/01.HYP.0000094221.86888.AE). The
outbreak question is motivated by [CDC drinking-water
surveillance](https://www.cdc.gov/mmwr/volumes/73/ss/ss7301a1.htm).
These sources provide context; this project’s findings come from its own
reproducible computations.
