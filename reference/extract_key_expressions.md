# Extract key expressions

Parses the script and returns the string literals passed as the first
argument to `handle$t()` or `handle$translate()`. Escape sequences in
the literals are resolved the same way as when the script runs, so the
keys match the strings passed to the `Translator`.

## Usage

``` r
extract_key_expressions(text, handle = "i18n")
```

## Arguments

- text:

  character with text of the script

- handle:

  character with Translator object handle (default: 'i18n')

## Value

vector of unique key expressions, in order of first appearance
