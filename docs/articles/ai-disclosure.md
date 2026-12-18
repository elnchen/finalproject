# AI assistance and review status

## Course policy and current status

The instructor permits AI tools as complementary aids with clear
documentation of where AI affected analysis or writing. The supplied
announcement also states: **“‘Produce a project’ or a similar global
prompt should not be used.”** The broad request below conflicts with
that instruction. Disclosure does not, by itself, establish that this
draft is acceptable for submission. Student review and clarification
with the teaching team remain necessary.

## Earlier proposal

The proposal already contained this disclosure before the current
session:

> Model: ChatGPT
>
> Prompt: Provide some examples of reference ideas; Are those ideas
> plausible; check grammar of my proposal and refine my language

The exact earlier model version and complete earlier conversation are
not available in this repository. They have not been reconstructed or
invented.

## Assistance on December 18, 2026

**Tool/model:** OpenAI Codex, identified as GPT-6 in this session. The
exact deployed model variant was not independently available. Codex used
parallel agents from the same session for the requirements audit and
each dataset analysis.

**Original user request, preserved verbatim:**

> I am gonna finish my final projects and here’s some requirement(not
> all of them are for final projects, you should extract the requirement
> for it), and my own repo with my proposal is here, you should
> sumamrize what I need to do and them actually do the
> projects<https://github.com/elnchen/finalproject>

Inputs were the existing repository/proposal, the instructor
announcements supplied as pasted text, and linked course instructions.
Codex read public documentation for data definitions and provenance and
ran local R computations on the packaged data.

**Where AI was used:**

- Extracting and organizing requirements; reviewing the existing
  proposal and repository infrastructure.
- Writing R preparation, fitting, prediction and diagnostic functions;
  tests; package documentation; reproduction scripts; and continuous
  integration configuration.
- Selecting and implementing data-processing details, model diagnostics,
  comparisons and sensitivity analyses consistent with the proposal.
  These decisions require student review and are described in each
  article.
- Drafting both analysis vignettes, abstracts, statistical
  interpretations, limitations, README content, bibliography additions,
  and disclosure/review documents.
- Running the analyses, generating tables/figures, building the pkgdown
  site, and checking the package. Numerical claims are computed from the
  data, rather than invented or manually filled in.

**Scoped work instructions used by Codex:**

1.  Audit final-project requirements in the supplied announcements and
    official course pages; exclude unrelated coursework and preserve the
    AI policy and lack of a stated final deadline.
2.  Implement the proposed NHANES analysis using unique participants
    aged 40+, account for smoking-question skip patterns, compare
    adjusted linear and natural-spline models on identical complete
    cases, examine uncertainty/diagnostics and sex interactions, and
    avoid national survey claims from the teaching sample.
3.  Implement the proposed CDC analysis after checking the mixed-event
    schema, restrict to relevant drinking-water systems, compare
    adjusted Poisson and negative-binomial working models, examine
    influential outbreaks and etiology sensitivity, and avoid causal or
    incidence claims.
4.  Integrate reproducible code, documented references, a pkgdown
    website, validation, and explicit disclosure; retain the original
    proposal.

These are summaries of the implementation instructions, not a claim that
the initial broad request was permitted by the course. This document
records substantial AI involvement rather than describing it as grammar
assistance only. No independent student review or teaching-team approval
is claimed. The student should preserve this disclosure, verify the
work, and explain the choices and findings in their own words before any
submission.
