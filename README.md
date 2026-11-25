
<!-- README.md is generated from README.Rmd. Please edit that file, then run devtools::build_readme() -->

# chef <img src="man/figures/logo.png" align="right" height="139" alt="chef hex sticker" />

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

Define a table once and serve it to the PDF, the web book or Shiny.

chef lets an R Markdown report define each table once and serve it to
every place the report is read: the paged PDF, the web book and Shiny
apps. In the paged PDF a table prints every row, with its caption
numbered and its rows kept whole across pages. In the web book and Shiny
the same data becomes an interactive table that readers filter, sort and
export. A report stops keeping a second copy of each table for each
output.

<img src="man/figures/README-paged.png" width="100%" alt="A page of a paged PDF holding a numbered table of stream crossing assessments, thirteen columns wide, its rows kept whole." />

*The first page of a 120-row table of stream crossing assessments,
printed by `chf_kable()` in a paged PDF.*

## Installation

``` r
pak::pak("NewGraphEnvironment/chef")
```

chef’s functions change between releases (see
[NEWS](https://www.newgraphenvironment.com/chef/news/index.html)); to
pin one, install it by its tag, as in
`pak::pak("NewGraphEnvironment/chef@v0.1.0")`. The paged PDF needs
pagedown 0.21 or later, and Chrome to print it.

## Example

`chf_kable()` builds the print table, and in a report chunk prints it as
the table; here, a few of the bundled crossings, with no scroll box:

``` r
library(chef)

f <- system.file("testdata", "pscis_assessments.csv", package = "chef")
crossings <- utils::read.csv(f, check.names = FALSE)[1:3, c(1:4, 10)]
chf_kable(crossings, caption_text = "Stream crossings assessed in 2019.", scroll = FALSE)
```

<table class="chf-kable table table-condensed table-responsive" style="font-size: 11px; margin-left: auto; margin-right: auto;">

<caption style="caption-side: top; font-size: initial !important;">

Stream crossings assessed in 2019.
</caption>

<thead>

<tr>

<th style="text-align:right;">

STREAM_CROSSING_ID
</th>

<th style="text-align:left;">

STREAM_NAME
</th>

<th style="text-align:left;">

ROAD_NAME
</th>

<th style="text-align:left;">

ASSESSMENT_DATE
</th>

<th style="text-align:right;">

FINAL_SCORE
</th>

</tr>

</thead>

<tbody>

<tr>

<td style="text-align:right;">

197380
</td>

<td style="text-align:left;">

Daves Creek
</td>

<td style="text-align:left;">

Adams FSR
</td>

<td style="text-align:left;">

2019-07-09
</td>

<td style="text-align:right;">

36
</td>

</tr>

<tr>

<td style="text-align:right;">

197381
</td>

<td style="text-align:left;">

South Stratton Creek
</td>

<td style="text-align:left;">

Adams FSR
</td>

<td style="text-align:left;">

2019-07-09
</td>

<td style="text-align:right;">

31
</td>

</tr>

<tr>

<td style="text-align:right;">

197382
</td>

<td style="text-align:left;">

North Stratton Creek
</td>

<td style="text-align:left;">

Adams FSR
</td>

<td style="text-align:left;">

2019-07-09
</td>

<td style="text-align:right;">

NA
</td>

</tr>

</tbody>

</table>

In a report, `chf_output()` tells the paged PDF from the web book and
Shiny, so one chunk gives each output its table:

``` r
if (chf_output() == "paged") {
  chf_kable(crossings, caption_text = "Stream crossings assessed in 2019.")
} else {
  chf_dt(crossings, caption_text = "Stream crossings assessed in 2019.")
}
```

## Learn more

- [The chef site](https://www.newgraphenvironment.com/chef/), and its
  [Reference](https://www.newgraphenvironment.com/chef/reference/index.html):
  every function, with a runnable example.
- [Get
  started](https://www.newgraphenvironment.com/chef/articles/chef.html):
  one table in the web book, the paged PDF and Shiny, and what chef does
  not do.

## Data

The bundled crossings are from the Provincial Stream Crossing
Information System (PSCIS) on the [BC Data
Catalogue](https://catalogue.data.gov.bc.ca/dataset/pscis-assessments).

## License

MIT © New Graph Environment Ltd.
