# Convert a string to snake_case

This function converts a given string to snake_case by replacing spaces
and special characters with underscores and converting all letters to
lowercase.

## Usage

``` r
to_snake_case(string)
```

## Arguments

- string:

  A character string that needs to be converted to snake_case.

## Value

A snake_case version of the input string.

## Examples

``` r
to_snake_case("Hello World")
#> [1] "hello_world"
to_snake_case("ConvertThisString")
#> [1] "convert_this_string"
```
