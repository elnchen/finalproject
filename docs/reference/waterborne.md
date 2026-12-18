# CDC outbreak surveillance snapshot used in BST260

A mixed-transmission-mode surveillance snapshot inherited unchanged from
`vjcitn/bst260project-template`, source revision `9eeb574` in this fork.
Each list entry is an outbreak report; fields may be absent. This is not
a water-only dataset. Use
[`clean_waterborne()`](https://elnchen.github.io/finalproject/reference/clean_waterborne.md)
to preserve the source fields and
[`waterborne_cohort()`](https://elnchen.github.io/finalproject/reference/waterborne_cohort.md)
to define the drinking-water comparison cohort.

## Usage

``` r
waterborne
```

## Format

A list of 66,713 outbreak reports, with named character fields.

## Source

<https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json>

## Note

The original template does not record its retrieval date. Internal row
timestamps are API metadata and are not asserted to be retrieval dates.
The data are reports, not a census of all illnesses or a population at
risk.

## Examples

``` r
data("waterborne", package="finalproject")
unique(unlist(lapply(waterborne, names)))
#>  [1] ":id"                          ":version"                    
#>  [3] ":created_at"                  ":updated_at"                 
#>  [5] "year"                         "month"                       
#>  [7] "state"                        "primary_mode"                
#>  [9] "etiology"                     "etiology_status"             
#> [11] "setting"                      "illnesses"                   
#> [13] "deaths"                       "water_exposure"              
#> [15] "water_type"                   "serotype_or_genotype"        
#> [17] "hospitalizations"             "info_on_hospitalizations"    
#> [19] "info_on_deaths"               "food_vehicle"                
#> [21] "ifsac_category"               "food_contaminated_ingredient"
#> [23] "animal_type"                 
waterborne[[1]]
#> $`:id`
#> [1] "row-hyg9-jcdi~yik4"
#> 
#> $`:version`
#> [1] "rv-vb33.4br8-pajm"
#> 
#> $`:created_at`
#> [1] "2024-12-20T19:57:31.962Z"
#> 
#> $`:updated_at`
#> [1] "2024-12-20T19:57:31.962Z"
#> 
#> $year
#> [1] "1971"
#> 
#> $month
#> [1] "2"
#> 
#> $state
#> [1] "California"
#> 
#> $primary_mode
#> [1] "Water"
#> 
#> $etiology
#> [1] "Copper"
#> 
#> $etiology_status
#> [1] "Confirmed"
#> 
#> $setting
#> [1] "Restaurant"
#> 
#> $illnesses
#> [1] "2"
#> 
#> $deaths
#> [1] "0"
#> 
#> $water_exposure
#> [1] "Drinking water"
#> 
#> $water_type
#> [1] "Community"
#> 
```
