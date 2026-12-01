# Check if an expression is a translation call

Check if an expression is a translation call

## Usage

``` r
is_translation_call(x, handle)
```

## Arguments

- x:

  expression to check

- handle:

  character with Translator object handle

## Value

TRUE if `x` is `handle$t()` or `handle$translate()` with a string
literal as the first argument. The handle can also be the last field of
a `$` chain, e.g. `session$userData$handle$t()`.
