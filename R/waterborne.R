#' Make the CDC outbreak list rectangular without imputing missing fields
#'
#' @param events A list of named outbreak records, as in [waterborne].
#' @return A data frame retaining every input record. Invalid numeric counts
#'   become missing and are flagged. `month_date` is the first of the reported
#'   month, a month-level plotting coordinate rather than an exact onset date;
#'   missing or invalid months remain missing. Missing months are not imputed;
#'   assigning day 1 does not establish the outbreak's actual onset day.
#' @export
#' @examples
#' x <- clean_waterborne(list(list(year = "2000", month = "2",
#'                                 illnesses = "3")))
#' x$month_date
clean_waterborne <- function(events) {
  if (!is.list(events) || is.data.frame(events)) {
    stop("events must be a list of named outbreak records")
  }
  if (!all(vapply(events, is.list, logical(1)))) {
    stop("every outbreak record must be a named list")
  }
  field <- function(name) vapply(events, function(event) {
    value <- event[[name]]
    if (is.null(value) || !length(value) || all(is.na(value))) {
      return(NA_character_)
    }
    value <- trimws(paste(value, collapse = ";"))
    if (!nzchar(value)) NA_character_ else value
  }, character(1))
  whole_number <- function(value, lower, upper = Inf) {
    number <- suppressWarnings(as.numeric(value))
    valid <- is.finite(number) & number == floor(number) &
      number >= lower & number <= upper
    number[!valid] <- NA_real_
    number
  }
  illnesses_raw <- field("illnesses")
  out <- data.frame(
    record = seq_along(events), outbreak_id = field(":id"),
    year = whole_number(field("year"), 1, 9999),
    month = whole_number(field("month"), 1, 12),
    state = field("state"), primary_mode = field("primary_mode"),
    water_exposure = field("water_exposure"), water_type = field("water_type"),
    illnesses = whole_number(illnesses_raw, 0),
    illnesses_invalid = !is.na(illnesses_raw) &
      is.na(whole_number(illnesses_raw, 0)),
    etiology = field("etiology"), stringsAsFactors = FALSE
  )
  out$month_date <- as.Date(rep(NA_character_, nrow(out)))
  dated <- !is.na(out$year) & !is.na(out$month)
  out$month_date[dated] <- as.Date(sprintf("%04d-%02d-01", out$year[dated],
                                          out$month[dated]))
  out$date_precision <- ifelse(dated, "month", "incomplete")
  out
}

#' Select comparable single-system drinking water outbreaks
#'
#' @param data A data frame returned by [clean_waterborne()].
#' @return A list with `data`, sequential inclusion `flow`, and
#'   `candidate_missingness`. The reference system is Individual/Private.
#'   Geography uses the four `datasets::state.region` groups with North Central
#'   renamed Midwest; Washington, DC is South. Territories and multistate
#'   records are excluded because this analysis has no single state region for
#'   them. Periods are 1971--1989, 1990--2008, and 2009 onwards (NORS began 2009).
#'   Counts must be positive integers; the packaged snapshot has minimum two.
#' @export
#' @examples
#' data(waterborne)
#' cohort <- waterborne_cohort(clean_waterborne(waterborne))
#' cohort$flow
waterborne_cohort <- function(data) {
  required <- c("primary_mode", "water_exposure", "water_type", "state",
                "year", "illnesses", "etiology")
  if (!is.data.frame(data) || !all(required %in% names(data))) {
    stop("data must contain the fields returned by clean_waterborne()")
  }
  data$region <- as.character(datasets::state.region[
    match(data$state, datasets::state.name)])
  data$region[data$state %in% c("District of Columbia", "Washington, DC")] <- "South"
  data$region[data$region == "North Central" & !is.na(data$region)] <- "Midwest"
  stages <- c("All records", "Primary mode exactly Water",
              "Exposure exactly Drinking water", "Single target water system",
              "Known state region", "Valid year since 1971",
              "Observed positive integer illness count")
  n <- nrow(data)
  keep <- rep(TRUE, n)
  counts <- n
  advance <- function(criterion) {
    keep <<- keep & !is.na(criterion) & criterion
    counts <<- c(counts, sum(keep))
  }
  advance(data$primary_mode == "Water")
  advance(data$water_exposure == "Drinking water")
  advance(data$water_type %in% c("Community", "Individual/Private"))
  candidates <- data[keep, , drop = FALSE]
  valid_count <- is.finite(data$illnesses) & data$illnesses > 0 &
    data$illnesses == floor(data$illnesses)
  advance(!is.na(data$region))
  advance(is.finite(data$year) & data$year >= 1971 & data$year == floor(data$year))
  advance(valid_count)
  out <- data[keep, , drop = FALSE]
  out$water_type <- factor(out$water_type,
                           levels = c("Individual/Private", "Community"))
  out$region <- factor(out$region, levels = c("Northeast", "Midwest", "South", "West"))
  out$period <- cut(out$year, breaks = c(1970, 1989, 2008, Inf),
                    labels = c("1971-1989", "1990-2008", "2009 onwards"))
  unknown <- is.na(out$etiology) | out$etiology == "Unknown"
  out$etiology_group <- factor(ifelse(unknown, "Unknown/not reported",
    ifelse(grepl("Legionella", out$etiology, fixed = TRUE),
           "Legionella reported", "Other reported")),
    levels = c("Other reported", "Legionella reported", "Unknown/not reported"))
  flow <- data.frame(stage = stages, retained = counts,
                     excluded_at_stage = c(0L, -diff(counts)))
  candidate_missingness <- data.frame(
    field = c("state region", "year", "illnesses", "etiology", "month coordinate"),
    missing_or_invalid = c(sum(is.na(candidates$region)),
      sum(is.na(candidates$year) | candidates$year < 1971),
      sum(!is.finite(candidates$illnesses) | candidates$illnesses <= 0),
      sum(is.na(candidates$etiology) | candidates$etiology == "Unknown"),
      if ("month_date" %in% names(candidates)) sum(is.na(candidates$month_date)) else NA_integer_)
  )
  list(data = out, flow = flow, candidate_missingness = candidate_missingness)
}

#' Fit stable Poisson and negative binomial outbreak-size working models
#'
#' @param data The complete analysis data from [waterborne_cohort()].
#' @param include_etiology Add the three-level recorded etiology group?
#' @return A list containing `poisson`, `negative_binomial`, `comparison`, and
#'   `initialization`. Both models use the identical rows and a log link, with
#'   water system, region, and period as predictors. Negative binomial starting
#'   values are obtained by direct likelihood optimization to avoid divergent
#'   IRLS steps for exceptionally large outbreaks, then refined by
#'   [MASS::glm.nb()]. `comparison` uses model-based Wald intervals.
#'   These are working comparisons of illness counts among reported outbreaks;
#'   neither an exposure denominator nor population incidence is available.
#' @export
#' @examples
#' data(waterborne)
#' cohort <- waterborne_cohort(clean_waterborne(waterborne))
#' fits <- fit_waterborne_models(cohort$data)
#' fits$comparison
fit_waterborne_models <- function(data, include_etiology = FALSE) {
  terms <- c("water_type", "period", "region")
  if (include_etiology) terms <- c(terms, "etiology_group")
  formula <- stats::reformulate(terms, response = "illnesses")
  mf <- stats::model.frame(formula, data = data, na.action = stats::na.fail)
  if (any(!is.finite(mf$illnesses) | mf$illnesses <= 0 |
          mf$illnesses != floor(mf$illnesses))) {
    stop("illnesses must be observed positive integer counts")
  }
  poisson <- stats::glm(formula, data = data, family = stats::poisson(),
                         na.action = stats::na.fail)
  x <- stats::model.matrix(poisson)
  if (qr(x)$rank < ncol(x)) stop("model matrix must have full column rank")
  y <- stats::model.response(mf)
  objective <- function(parameters) {
    eta <- drop(x %*% parameters[seq_len(ncol(x))])
    log_theta <- parameters[length(parameters)]
    if (any(!is.finite(eta)) || any(abs(eta) > 700) ||
        !is.finite(log_theta) || abs(log_theta) > 20) return(1e100)
    -sum(stats::dnbinom(y, mu = exp(eta), size = exp(log_theta), log = TRUE))
  }
  initial <- stats::optim(c(stats::coef(poisson), log(0.3)), objective,
                          method = "BFGS", control = list(maxit = 2000,
                                                          reltol = 1e-11))
  if (initial$convergence != 0L || !is.finite(initial$value)) {
    stop("negative binomial likelihood initialization did not converge")
  }
  negative_binomial <- MASS::glm.nb(formula, data = data,
    start = initial$par[seq_len(ncol(x))],
    init.theta = exp(initial$par[length(initial$par)]),
    control = stats::glm.control(maxit = 100), na.action = stats::na.fail)
  if (!isTRUE(negative_binomial$converged) ||
      !is.null(negative_binomial$th.warn)) {
    stop("negative binomial fit did not converge cleanly")
  }
  compare <- function(model, label) {
    estimate <- stats::coef(summary(model))["water_typeCommunity", ]
    data.frame(model = label, n = stats::nobs(model), AIC = stats::AIC(model),
      pearson_dispersion = sum(stats::residuals(model, type = "pearson")^2) /
        stats::df.residual(model),
      mean_count_ratio = exp(estimate[1]),
      lower_95 = exp(estimate[1] - stats::qnorm(0.975) * estimate[2]),
      upper_95 = exp(estimate[1] + stats::qnorm(0.975) * estimate[2]),
      row.names = NULL)
  }
  list(poisson = poisson, negative_binomial = negative_binomial,
       comparison = rbind(compare(poisson, "Poisson"),
                           compare(negative_binomial, "Negative binomial")),
       initialization = list(convergence = initial$convergence,
         log_likelihood = -initial$value,
         refined_log_likelihood = as.numeric(stats::logLik(negative_binomial))))
}

#' Assess the influence of the largest reported drinking water outbreaks
#'
#' @param data The complete analysis data from [waterborne_cohort()].
#' @return A data frame with the same adjusted negative binomial contrast for
#'   the full sample, removal of all observations tied for maximum size, and
#'   removal above the empirical 99th percentile (type 7). Tied values at the
#'   percentile remain; no individual observation is selected arbitrarily.
#' @export
#' @examples
#' data(waterborne)
#' cohort <- waterborne_cohort(clean_waterborne(waterborne))
#' waterborne_sensitivity(cohort$data)
waterborne_sensitivity <- function(data) {
  maximum <- max(data$illnesses)
  percentile <- as.numeric(stats::quantile(data$illnesses, 0.99, type = 7))
  subsets <- list(
    "All eligible outbreaks" = rep(TRUE, nrow(data)),
    "Remove all maximum-size outbreaks" = data$illnesses < maximum,
    "Remove above 99th percentile" = data$illnesses <= percentile)
  results <- lapply(seq_along(subsets), function(i) {
    keep <- subsets[[i]]
    fit <- fit_waterborne_models(data[keep, , drop = FALSE])
    row <- fit$comparison[2, , drop = FALSE]
    data.frame(analysis = names(subsets)[i], removed = sum(!keep),
      size_cutoff = c(Inf, maximum, percentile)[i], row, row.names = NULL)
  })
  do.call(rbind, results)
}
