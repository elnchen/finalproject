test_that("ragged records preserve missingness and flag invalid counts", {
  records <- list(
    list(year = "2000", month = "2", illnesses = "2"),
    list(year = "2001", illnesses = "-1"),
    list(year = "2002", month = "13", illnesses = "2.5"),
    list(year = "2003.5", month = "3", illnesses = "unknown"),
    list(year = "2004", month = "", illnesses = "Inf"),
    list(year = "2005", month = "5"),
    list(year = "2006", month = "6", illnesses = "0"))
  cleaned <- clean_waterborne(records)
  expect_equal(nrow(cleaned), 7L)
  expect_equal(cleaned$illnesses, c(2, NA, NA, NA, NA, NA, 0))
  expect_equal(cleaned$illnesses_invalid,
               c(FALSE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE))
  expect_equal(cleaned$month_date[1], as.Date("2000-02-01"))
  expect_true(all(is.na(cleaned$month_date[2:5])))
  expect_equal(cleaned$date_precision, c("month", rep("incomplete", 4),
                                        "month", "month"))
  expect_true(all(is.na(cleaned$etiology)))
  expect_error(clean_waterborne(data.frame(year = 2000)), "list")
  expect_error(clean_waterborne(list("not a named record")), "record")
})

test_that("cohort excludes nonwater, ambiguous exposures, and unusable outcomes", {
  record <- list(year = "2001", month = "4", state = "Wisconsin",
                 primary_mode = "Water", water_exposure = "Drinking water",
                 water_type = "Community", illnesses = "10")
  alter <- function(...) utils::modifyList(record, list(...))
  records <- list(record,
    alter(primary_mode = "Food"),
    alter(water_exposure = "Recreational water -- treated"),
    alter(water_exposure = "Drinking water;Other/Environmental water"),
    alter(water_type = "Community;Individual/Private"),
    alter(state = "Puerto Rico"),
    alter(illnesses = "-2"), alter(illnesses = "0"),
    alter(year = "1960"),
    alter(state = "District of Columbia", water_type = "Individual/Private"))
  cohort <- waterborne_cohort(clean_waterborne(records))
  expect_equal(cohort$data$record, c(1L, 10L))
  expect_equal(as.character(cohort$data$region), c("Midwest", "South"))
  expect_equal(cohort$flow$retained, c(10, 9, 7, 6, 5, 4, 2))
  expect_equal(sum(cohort$flow$excluded_at_stage), 8)
  expect_equal(levels(cohort$data$water_type)[1], "Individual/Private")
  expect_equal(as.character(cohort$data$period), rep("1990-2008", 2))
})

test_that("recorded etiology and NORS period boundaries are transparent", {
  make <- function(year, etiology = NULL) list(year = as.character(year),
    state = "New York", primary_mode = "Water", water_exposure = "Drinking water",
    water_type = "Community", illnesses = "2", etiology = etiology)
  cohort <- waterborne_cohort(clean_waterborne(list(make(1989, "Unknown"),
    make(1990, "Legionella pneumophila;Legionella unknown"),
    make(2008, "Giardia duodenalis"), make(2009))))$data
  expect_equal(as.character(cohort$period),
               c("1971-1989", "1990-2008", "1990-2008", "2009 onwards"))
  expect_equal(as.character(cohort$etiology_group),
    c("Unknown/not reported", "Legionella reported", "Other reported",
      "Unknown/not reported"))
  expect_true(all(is.na(cohort$month_date)))
  expect_equal(nrow(cohort), 4L) # Missing month is not an analysis exclusion.
})

test_that("packaged snapshot yields comparable converged working models", {
  data("waterborne", package = "finalproject", envir = environment())
  cohort <- waterborne_cohort(clean_waterborne(waterborne))
  expect_equal(cohort$flow$retained, c(66713, 3106, 1256, 792, 782, 782, 782))
  fits <- fit_waterborne_models(cohort$data)
  expect_equal(fits$comparison$n, c(782L, 782L))
  expect_true(fits$negative_binomial$converged)
  expect_equal(fits$initialization$log_likelihood,
               fits$initialization$refined_log_likelihood, tolerance = 1e-5)
  expect_gt(fits$comparison$pearson_dispersion[1], 1000)
  expect_lt(fits$comparison$AIC[2], fits$comparison$AIC[1])
  expect_equal(fits$comparison$mean_count_ratio[2], 1.2636, tolerance = 0.001)
  incomplete <- cohort$data
  incomplete$illnesses[1] <- NA_real_
  expect_error(fit_waterborne_models(incomplete), "missing")
  invalid <- cohort$data
  invalid$illnesses[1] <- -1
  expect_error(fit_waterborne_models(invalid), "positive integer")
})
