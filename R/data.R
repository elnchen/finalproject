#' CDC outbreak surveillance snapshot used in BST260
#'
#' A mixed-transmission-mode surveillance snapshot inherited unchanged from
#' `vjcitn/bst260project-template`, source revision `9eeb574` in this fork.
#' Each list entry is an outbreak report; fields may be absent. This is not a
#' water-only dataset. Use [clean_waterborne()] to preserve the source fields and
#' [waterborne_cohort()] to define the drinking-water comparison cohort.
#' @format A list of 66,713 outbreak reports, with named character fields.
#' @source <https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json>
#' @note The original template does not record its retrieval date. Internal
#'   row timestamps are API metadata and are not asserted to be retrieval dates.
#'   The data are reports, not a census of all illnesses or a population at risk.
#' @examples
#' data("waterborne", package="finalproject")
#' unique(unlist(lapply(waterborne, names)))
#' waterborne[[1]]
"waterborne"
