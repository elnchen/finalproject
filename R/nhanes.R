#' Prepare a participant-level NHANES teaching cohort
#'
#' Removes repeat participant IDs from the resampled `NHANES::NHANES` teaching
#' data (the bundled version 2.1.0 snapshot), restricts age, derives smoking
#' status, and records complete-case
#' exclusions. Duplicate IDs must agree on every analysis source variable.
#' Never smokers have `Smoke100 == "No"`; their missing `SmokeNow` is structural
#' and is not treated as missing smoking status. These unweighted, deduplicated
#' teaching data do not support nationally representative or survey-design
#' inference.
#'
#' @param data A data frame with ID, Age, BMI, BPSysAve, Gender, Race1,
#'   Smoke100, SmokeNow, and SurveyYr. Defaults to the bundled analysis-variable
#'   extract of `NHANES::NHANES` version 2.1.0, so upstream package updates
#'   cannot silently change the input. See `inst/extdata/nhanes-provenance.txt`.
#' @param min_age Minimum age in years, inclusive; defaults to 40.
#' @return A list with `eligible` (unique age-eligible participants), `analysis`
#'   (complete cases), `flow` (sample accounting), and `missingness`.
#' @export
#' @examples
#' cohort <- prepare_nhanes()
#' cohort$flow
prepare_nhanes <- function(data = NULL, min_age = 40) {
  if (is.null(data)) {
    snapshot <- system.file("extdata", "nhanes-2.1.0.rds", package = "finalproject")
    if (!nzchar(snapshot)) stop("The bundled NHANES snapshot is missing; reinstall finalproject.")
    data <- readRDS(snapshot)
  }
  required <- c("ID", "Age", "BMI", "BPSysAve", "Gender", "Race1",
                "Smoke100", "SmokeNow", "SurveyYr")
  if (!is.data.frame(data) || !all(required %in% names(data))) {
    stop("data must contain: ", paste(required, collapse = ", "))
  }
  if (length(min_age) != 1L || !is.numeric(min_age) ||
      !is.finite(min_age) || min_age < 0) {
    stop("min_age must be one nonnegative, finite number.")
  }
  if (anyNA(data$ID)) stop("Participant IDs must not be missing.")
  if (!all(vapply(data[c("Age", "BMI", "BPSysAve")], is.numeric, logical(1)))) {
    stop("Age, BMI, and BPSysAve must be numeric.")
  }
  source <- data[required]
  distinct <- source[!duplicated(source), , drop = FALSE]
  if (anyDuplicated(distinct$ID)) {
    stop("Duplicate IDs have conflicting analysis source values.")
  }
  unique_data <- source[!duplicated(source$ID), , drop = FALSE]
  eligible <- unique_data[!is.na(unique_data$Age) &
                            unique_data$Age >= min_age, , drop = FALSE]
  smoke100 <- as.character(eligible$Smoke100)
  smoke_now <- as.character(eligible$SmokeNow)
  smoking <- rep(NA_character_, nrow(eligible))
  smoking[which(smoke100 == "No")] <- "Never"
  smoking[which(smoke100 == "Yes" & smoke_now == "No")] <- "Former"
  smoking[which(smoke100 == "Yes" & smoke_now == "Yes")] <- "Current"
  eligible$Smoking <- factor(smoking, levels = c("Never", "Former", "Current"))
  for (nm in c("Gender", "Race1", "SurveyYr")) {
    eligible[[nm]] <- factor(eligible[[nm]])
  }
  eligible$BMICategory <- cut(
    eligible$BMI, breaks = c(-Inf, 18.5, 25, 30, Inf), right = FALSE,
    labels = c("Below 18.5", "18.5 to <25", "25 to <30", "30 or above")
  )
  model_vars <- c("BPSysAve", "BMI", "Age", "Gender", "Race1", "Smoking", "SurveyYr")
  missingness <- data.frame(
    variable = model_vars,
    n_missing = vapply(eligible[model_vars], function(x) sum(is.na(x)), integer(1)),
    row.names = NULL
  )
  missingness$pct_missing <- if (nrow(eligible)) {
    100 * missingness$n_missing / nrow(eligible)
  } else rep(NA_real_, nrow(missingness))
  analysis <- droplevels(eligible[stats::complete.cases(eligible[model_vars]), , drop = FALSE])
  if (nrow(analysis) && any(!is.finite(as.matrix(analysis[c("Age", "BMI", "BPSysAve")])))) {
    stop("Complete cases must have finite Age, BMI, and BPSysAve values.")
  }
  flow <- data.frame(
    stage = c("Input teaching rows", "Repeated ID rows removed", "Unique participants",
              "Missing age", "Younger than minimum age", "Age-eligible participants",
              "Incomplete model records removed", "Primary complete cases"),
    n = c(nrow(data), nrow(data) - nrow(unique_data), nrow(unique_data),
          sum(is.na(unique_data$Age)), sum(unique_data$Age < min_age, na.rm = TRUE),
          nrow(eligible), nrow(eligible) - nrow(analysis), nrow(analysis))
  )
  list(eligible = eligible, analysis = analysis, flow = flow,
       missingness = missingness, min_age = min_age,
       source_version = attr(data, "NHANES_version"))
}

#' Fit linear and natural-spline BMI models on identical complete cases
#'
#' Fits unweighted ordinary least squares models adjusted for age, the data's
#' binary Gender variable, Race1, never/former/current smoking, and survey cycle.
#' A prespecified three-degree-of-freedom BMI spline is the default. Returns
#' conventional nested F comparisons, Gaussian AIC, HC3 robust covariance and
#' coefficient intervals, and exploratory sex-interaction and nonlinear-age
#' sensitivity models. None of these calculations incorporates NHANES survey
#' weights, clustering, or stratification.
#'
#' @param cohort A list returned by [prepare_nhanes()].
#' @param spline_df Integer degrees of freedom for the BMI natural spline,
#'   at least 2. Defaults to 3; not selected by searching significance levels.
#' @return A list containing `data`, `models`, `comparison`, `nonlinearity`,
#'   `sex_interaction`, `robust_tests`, `covariance`, `linear_bmi`, and `diagnostics`.
#'   Confidence intervals in `linear_bmi` use HC3 and a normal approximation;
#'   nested F-test p-values use the conventional homoskedastic model.
#' @export
#' @examples
#' fit <- fit_nhanes_models()
#' fit$comparison
fit_nhanes_models <- function(cohort = prepare_nhanes(), spline_df = 3L) {
  if (!is.list(cohort) || !is.data.frame(cohort$analysis)) {
    stop("cohort must be returned by prepare_nhanes().")
  }
  if (length(spline_df) != 1L || !is.numeric(spline_df) || !is.finite(spline_df) ||
      spline_df < 2 || spline_df != as.integer(spline_df)) {
    stop("spline_df must be an integer of at least 2.")
  }
  d <- cohort$analysis
  needed <- c("BPSysAve", "BMI", "Age", "Gender", "Race1", "Smoking", "SurveyYr")
  if (!all(needed %in% names(d)) || nrow(d) < 20L ||
      anyNA(d[needed]) || length(unique(d$BMI)) <= spline_df) {
    stop("The analysis needs at least 20 complete records and sufficient distinct BMI values.")
  }
  if (any(vapply(d[c("Gender", "Race1", "Smoking", "SurveyYr")],
                 function(x) length(unique(x)) < 2L, logical(1)))) {
    stop("Each adjustment factor needs at least two observed levels.")
  }
  linear <- stats::lm(BPSysAve ~ BMI + Age + Gender + Race1 + Smoking + SurveyYr,
                      data = d, na.action = stats::na.fail)
  spline <- stats::lm(BPSysAve ~ splines::ns(BMI, df = spline_df) + Age + Gender +
                        Race1 + Smoking + SurveyYr, data = d, na.action = stats::na.fail)
  interaction <- stats::lm(BPSysAve ~ splines::ns(BMI, df = spline_df) * Gender +
                             Age + Race1 + Smoking + SurveyYr,
                           data = d, na.action = stats::na.fail)
  age_spline <- stats::lm(BPSysAve ~ splines::ns(BMI, df = spline_df) +
                            splines::ns(Age, df = 3) + Gender + Race1 + Smoking + SurveyYr,
                          data = d, na.action = stats::na.fail)
  models <- list(linear = linear, spline = spline, interaction = interaction,
                 age_spline = age_spline)
  covariance <- lapply(models, nhanes_hc3)
  comparison <- data.frame(
    model = c("Linear BMI", "BMI spline", "BMI spline by sex", "BMI and age splines"),
    n = vapply(models, stats::nobs, numeric(1)),
    parameters = vapply(models, function(m) attr(stats::logLik(m), "df"), numeric(1)),
    AIC = vapply(models, stats::AIC, numeric(1)),
    adjusted_r_squared = vapply(models, function(m) summary(m)$adj.r.squared, numeric(1)),
    row.names = NULL
  )
  comparison$delta_AIC <- comparison$AIC - min(comparison$AIC)
  slope <- unname(stats::coef(linear)["BMI"])
  se <- sqrt(covariance$linear["BMI", "BMI"])
  linear_bmi <- data.frame(estimate = slope, std_error_HC3 = se,
                           lower = slope - stats::qnorm(0.975) * se,
                           upper = slope + stats::qnorm(0.975) * se)
  diagnostics <- do.call(rbind, lapply(names(models), function(nm) {
    m <- models[[nm]]
    cook <- stats::cooks.distance(m)
    data.frame(model = nm, residual_sd = summary(m)$sigma,
               max_cooks_distance = max(cook),
               n_cooks_above_4_over_n = sum(cook > 4 / stats::nobs(m)),
               max_leverage = max(stats::hatvalues(m)))
  }))
  # A spline is linear exactly when its component orthogonal to {1, BMI}
  # vanishes. The right singular vectors express those restrictions without
  # assuming that any particular ns() basis coefficient represents curvature.
  spline_x <- stats::model.matrix(spline)
  bmi_columns <- grep("^splines::ns\\(BMI", colnames(spline_x))
  nonlinear_basis <- qr.resid(qr(cbind(1, d$BMI)), spline_x[, bmi_columns, drop = FALSE])
  decomposition <- svd(nonlinear_basis)
  curvature_rank <- sum(decomposition$d > max(decomposition$d) * 1e-8)
  restrictions <- matrix(0, curvature_rank, ncol(spline_x))
  restrictions[, bmi_columns] <- t(decomposition$v[, seq_len(curvature_rank), drop = FALSE])
  interaction_columns <- grep(":Gender", names(stats::coef(interaction)), fixed = TRUE)
  interaction_restrictions <- diag(length(stats::coef(interaction)))[interaction_columns, , drop = FALSE]
  robust_tests <- rbind(
    nhanes_wald(spline, covariance$spline, restrictions, "BMI nonlinearity"),
    nhanes_wald(interaction, covariance$interaction, interaction_restrictions, "BMI spline by sex")
  )
  list(data = d, models = models, comparison = comparison,
       nonlinearity = stats::anova(linear, spline),
       sex_interaction = stats::anova(spline, interaction),
       robust_tests = robust_tests, covariance = covariance, linear_bmi = linear_bmi,
       diagnostics = diagnostics, spline_df = spline_df)
}

# HC3 Wald tests use asymptotic chi-squared reference distributions.
nhanes_wald <- function(model, covariance, restrictions, label) {
  contrast <- restrictions %*% stats::coef(model)
  contrast_covariance <- restrictions %*% covariance %*% t(restrictions)
  statistic <- as.numeric(t(contrast) %*% solve(contrast_covariance, contrast))
  data.frame(test = label, chi_squared = statistic, df = nrow(restrictions),
             p_value = stats::pchisq(statistic, df = nrow(restrictions), lower.tail = FALSE))
}

# HC3 sandwich covariance for full-rank unweighted least-squares models.
nhanes_hc3 <- function(model) {
  x <- stats::model.matrix(model)
  if (model$rank != ncol(x)) stop("A model is rank deficient; simplify its predictors.")
  leverage <- stats::hatvalues(model)
  if (any(leverage >= 1 - sqrt(.Machine$double.eps))) {
    stop("HC3 covariance is undefined for observations with leverage one.")
  }
  bread <- solve(crossprod(x))
  score <- x * as.numeric(stats::residuals(model) / (1 - leverage))
  out <- bread %*% crossprod(score) %*% bread
  dimnames(out) <- list(colnames(x), colnames(x))
  out
}

#' Predict case-mix-standardized systolic blood pressure across BMI
#'
#' For each BMI, replaces every complete-case participant's BMI with that value,
#' then averages the fitted means over their observed covariates. The interval
#' is a pointwise normal-approximation confidence interval for that average,
#' conditional on the observed case mix, using the HC3 sandwich covariance.
#' It is neither a prediction interval for individuals nor a causal or national
#' population estimate. Predictions outside observed BMI support are rejected.
#'
#' @param object A list returned by [fit_nhanes_models()].
#' @param bmi Numeric BMI values. Defaults to a grid between the 1st and 99th
#'   percentiles of complete-case BMI to avoid emphasizing sparse extremes.
#' @param model One of `"linear"`, `"spline"`, `"interaction"`, `"age_spline"`.
#' @param level Confidence level strictly between 0 and 1.
#' @param sex Optional observed Gender level; for the interaction model,
#'   fixes Gender to that value while standardizing other covariates over all
#'   participants. Defaults to the observed Gender distribution.
#' @return A data frame with BMI, model, estimate, std_error, lower, and upper.
#' @export
#' @examples
#' fit <- fit_nhanes_models()
#' predict_nhanes(fit, bmi = c(25, 30))
predict_nhanes <- function(object, bmi = NULL, model = "spline", level = 0.95,
                           sex = NULL) {
  if (!is.list(object) || !is.data.frame(object$data) ||
      !model %in% names(object$models)) {
    stop("object and model must identify a fitted NHANES model.")
  }
  if (length(level) != 1L || !is.numeric(level) || !is.finite(level) ||
      level <= 0 || level >= 1) stop("level must be between 0 and 1.")
  d <- object$data
  if (is.null(bmi)) {
    limits <- stats::quantile(d$BMI, c(0.01, 0.99), names = FALSE)
    bmi <- seq(limits[1], limits[2], length.out = 100)
  }
  if (!is.numeric(bmi) || !length(bmi) || any(!is.finite(bmi)) ||
      any(bmi < min(d$BMI) | bmi > max(d$BMI))) {
    stop("bmi must contain finite values within the observed BMI range.")
  }
  if (!is.null(sex)) {
    if (length(sex) != 1L || !sex %in% levels(d$Gender)) {
      stop("sex must be one observed Gender level.")
    }
    d$Gender <- factor(rep(sex, nrow(d)), levels = levels(d$Gender))
  }
  m <- object$models[[model]]
  terms <- stats::delete.response(stats::terms(m))
  result <- lapply(bmi, function(value) {
    d$BMI <- value
    mf <- stats::model.frame(terms, d, xlev = m$xlevels, na.action = stats::na.fail)
    x <- stats::model.matrix(terms, mf, contrasts.arg = m$contrasts)
    x_bar <- colMeans(x)
    estimate <- sum(x_bar * stats::coef(m))
    se <- sqrt(max(0, as.numeric(t(x_bar) %*% object$covariance[[model]] %*% x_bar)))
    data.frame(BMI = value, model = model, estimate = estimate, std_error = se,
               lower = estimate - stats::qnorm((1 + level) / 2) * se,
               upper = estimate + stats::qnorm((1 + level) / 2) * se)
  })
  do.call(rbind, result)
}
