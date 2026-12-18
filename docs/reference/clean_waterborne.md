# Make the CDC outbreak list rectangular without imputing missing fields

Make the CDC outbreak list rectangular without imputing missing fields

## Usage

``` r
clean_waterborne(events)
```

## Arguments

- events:

  A list of named outbreak records, as in
  [waterborne](https://elnchen.github.io/finalproject/reference/waterborne.md).

## Value

A data frame retaining every input record. Invalid numeric counts become
missing and are flagged. `month_date` is the first of the reported
month, a month-level plotting coordinate rather than an exact onset
date; missing or invalid months remain missing. Missing months are not
imputed; assigning day 1 does not establish the outbreak's actual onset
day.

## Examples

``` r
x <- clean_waterborne(list(list(year = "2000", month = "2",
                                illnesses = "3")))
x$month_date
#> [1] "2000-02-01"
```
