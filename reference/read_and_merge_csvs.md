# Read and merge CSVs

This function reads and merges data from multiple csv files in given
folder.

## Usage

``` r
read_and_merge_csvs(dir_path, sep = ",", encoding = "UTF-8")
```

## Arguments

- dir_path:

  character with path to directory with csv files

- sep:

  fields separator

- encoding:

  encoding of the files

## Value

data.frame with CSV files content
