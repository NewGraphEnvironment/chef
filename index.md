# chef

Define a table once and serve it to the PDF, the web book or Shiny.

chef lets an R Markdown report define each table once and serve it to
every place the report is read: the paged PDF, the web book and Shiny
apps. In the paged PDF a table prints every row, with its caption
numbered and its rows kept whole across pages. In the web book and Shiny
the same data becomes an interactive table that readers filter, sort and
export. A report stops keeping a second copy of each table for each
output.

![A page of a paged PDF holding a numbered table of stream inventory
sample sites, eleven columns wide, its rows kept
whole.](reference/figures/README-paged.png)

*The first page of a 120-row table of stream inventory sample sites,
printed by
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
in a paged PDF.*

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

[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
builds the print table, and in a report chunk prints it as the table;
here, a few of the bundled sample sites, with no scroll box:

``` r

library(chef)

f <- system.file("testdata", "fiss_sample_sites.csv", package = "chef")
sites <- utils::read.csv(f, check.names = FALSE)[1:3, c(1:3, 5, 7)]
chf_kable(sites, caption_text = "Stream inventory sample sites.", scroll = FALSE)
```

| STREAM_SAMPLE_SITE_ID | GAZETTED_NAME  | SURVEY_DATE | CHANNEL_WIDTH | GRADIENT |
|----------------------:|:---------------|:------------|--------------:|---------:|
|                 17305 | PHILLIPS RIVER | 2000-09-06  |         18.07 |     2.33 |
|                 17306 | PHILLIPS RIVER | 2000-09-07  |         13.60 |     5.67 |
|                 17423 | MALLARD CREEK  | 1998-08-22  |          2.42 |    10.75 |

Stream inventory sample sites. {.table .chf-kable .table
.table-condensed .table-responsive
style="font-size: 11px; margin-left: auto; margin-right: auto;"}

In a report,
[`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md)
tells the paged PDF from the web book and Shiny, so one chunk gives each
output its table:

``` r

if (chf_output() == "paged") {
  chf_kable(sites, caption_text = "Stream inventory sample sites.")
} else {
  chf_lt(sites, caption_text = "Stream inventory sample sites.")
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

The bundled sample sites are from [Stream Inventory Sample
Sites](https://catalogue.data.gov.bc.ca/dataset/stream-inventory-sample-sites)
on the BC Data Catalogue, and contain information licensed under the
Open Government Licence – British Columbia.

## License

MIT © New Graph Environment Ltd.
