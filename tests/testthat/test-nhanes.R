test_that("teaching resamples become one participant per analysis record", {
  cohort <- prepare_nhanes()
  expect_equal(cohort$flow$n[cohort$flow$stage == "Input teaching rows"], 10000)
  expect_equal(cohort$flow$n[cohort$flow$stage == "Unique participants"], 6779)
  expect_equal(nrow(cohort$eligible), 2879)
  expect_equal(nrow(cohort$analysis), 2742)
  expect_equal(anyDuplicated(cohort$analysis$ID), 0L)
  expect_true(all(cohort$analysis$Age >= 40))
  expect_true(all(stats::complete.cases(cohort$analysis[c(
    "BMI", "BPSysAve", "Age", "Gender", "Race1", "Smoking", "SurveyYr"
  )])))
})

test_that("skip-pattern smoking missingness retains never smokers", {
  tiny <- data.frame(ID = 1:5, Age = 50, BMI = 25, BPSysAve = 120,
                     Gender = "female", Race1 = "White", SurveyYr = "2009_10",
                     Smoke100 = c("No", "Yes", "Yes", "Yes", NA),
                     SmokeNow = c(NA, "No", "Yes", NA, NA))
  cohort <- prepare_nhanes(tiny)
  expect_equal(as.character(cohort$eligible$Smoking),
               c("Never", "Former", "Current", NA, NA))
  expect_equal(cohort$analysis$ID, 1:3)
  expect_equal(cohort$missingness$n_missing[cohort$missingness$variable == "Smoking"], 2)
})

test_that("conflicting repeated participants cannot silently change results", {
  tiny <- prepare_nhanes()$eligible[1:2, ]
  repeated <- rbind(tiny, tiny[1, ])
  expect_equal(nrow(prepare_nhanes(repeated)$eligible), 2)
  repeated$BMI[3] <- repeated$BMI[3] + 1
  expect_error(prepare_nhanes(repeated), "conflicting")
  repeated$ID[1] <- NA
  expect_error(prepare_nhanes(repeated), "IDs must not be missing")
  expect_error(prepare_nhanes(tiny, min_age = -1), "min_age")
})

test_that("model comparisons share records and test the intended dimensions", {
  fit <- fit_nhanes_models()
  expect_equal(length(unique(fit$comparison$n)), 1L)
  expect_equal(fit$nonlinearity$Df[2], 2)
  expect_equal(fit$sex_interaction$Df[2], 3)
  expect_equal(fit$robust_tests$df, c(2L, 3L))
  expect_gte(fit$nonlinearity$`Sum of Sq`[2], 0)
  expect_gt(fit$linear_bmi$estimate, 0)
  expect_true(all(fit$robust_tests$p_value >= 0 & fit$robust_tests$p_value <= 1))
  expect_error(fit_nhanes_models(spline_df = 1), "at least 2")
})

test_that("standardization preserves training spline knots and propagates uncertainty", {
  fit <- fit_nhanes_models()
  curve <- predict_nhanes(fit, bmi = c(25, 30))
  reference <- vapply(c(25, 30), function(bmi) {
    newdata <- fit$data
    newdata$BMI <- bmi
    mean(stats::predict(fit$models$spline, newdata = newdata))
  }, numeric(1))
  expect_equal(curve$estimate, reference, tolerance = 1e-8)
  expect_true(all(curve$lower < curve$estimate & curve$estimate < curve$upper))
  expect_true(all(curve$std_error > 0))
  expect_error(predict_nhanes(fit, bmi = 100), "observed BMI range")
  expect_error(predict_nhanes(fit, bmi = 25, level = 1), "between 0 and 1")
  expect_error(predict_nhanes(fit, bmi = 25, sex = "unobserved"), "observed Gender")
})
