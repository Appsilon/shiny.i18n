# Collect translation keys from a parsed expression

Walks the expression depth-first and returns the keys of all translation
calls (see
[`is_translation_call()`](https://appsilon.github.io/shiny.i18n/reference/is_translation_call.md))
in source order.

## Usage

``` r
collect_translation_keys(x, handle)
```

## Arguments

- x:

  call or pairlist to inspect

- handle:

  character with Translator object handle

## Value

vector of characters with key expressions
