# Check if an expression refers to the Translator handle

Check if an expression refers to the Translator handle

## Usage

``` r
is_handle(x, handle)
```

## Arguments

- x:

  expression to check

- handle:

  character with Translator object handle

## Value

TRUE if `x` is the symbol `handle` or a `$` call whose last field is
`handle` (e.g. `session$userData$handle`)
