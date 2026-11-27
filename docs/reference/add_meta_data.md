# Add a variable to declare to metadata

This function adds one variable with descriptions to an existing object
of the class metadata.

## Usage

``` r
add_meta_data(meta_data, variable_name, ...)
```

## Arguments

- meta_data:

  The object of the class metadata created with create_meta_data().

- variable_name:

  The name of the added variable provided as a character string.

- ...:

  Any number of variable attributes provided as character strings or
  lists (see examples).

## Value

An updated object of class "metadata".

## Examples

``` r
meta_data <- create_meta_data() #create object
meta_data <- add_meta_data(meta_data, variable_name = "session") #a self-explanatory variable
meta_data <- add_meta_data(meta_data, variable_name = "response_time", Description = "Response time in milliseconds", Units = "ms") #provide information for reaction time variable
meta_data <- add_meta_data(meta_data, variable_name = "age", Description = "Age of the participant", Type = "integer", Units = "years") #provide information for the age variable
meta_data <- add_meta_data(meta_data = meta_data, variable_name = "condition", Levels = list("experimental"="500 ml of pure alcohol", "control"="a sober session")) # note that labels for conditions are provided as a named list called Levels.
meta_data #show resulting structure
#> $session
#> list()
#> 
#> $response_time
#> $response_time$Description
#> [1] "Response time in milliseconds"
#> 
#> $response_time$Units
#> [1] "ms"
#> 
#> 
#> $age
#> $age$Description
#> [1] "Age of the participant"
#> 
#> $age$Type
#> [1] "integer"
#> 
#> $age$Units
#> [1] "years"
#> 
#> 
#> $condition
#> $condition$Levels
#> $condition$Levels$experimental
#> [1] "500 ml of pure alcohol"
#> 
#> $condition$Levels$control
#> [1] "a sober session"
#> 
#> 
#> 
#> attr(,"class")
#> [1] "metadata"
```
