# Changelog

## chef 0.4.5

- A
  [`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
  column’s filter box, and lt’s column menu, now open whole however few
  rows a filter leaves
  ([\#116](https://github.com/NewGraphEnvironment/chef/issues/116)).
  Before, once a filter left a row or none, the box was cut off at the
  table’s bottom, on a pkgdown page and on any other page, and on a
  narrow screen a wide box could start past the table’s left edge. While
  a box is open, what follows the table moves down to make room for it.

- [`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)‘s
  help page now says that a column shown as HTML with
  [`lt::lt_html()`](https://rdrr.io/pkg/lt/man/lt_html.html) is filtered
  by its cells’ source, as lt filters it: its checklist lists the tags
  and a typed condition matches a word that is only in a tag, and with
  lt 1.0 the CSV carries the tags
  ([\#115](https://github.com/NewGraphEnvironment/chef/issues/115)). Its
  last example gives such a column a checklist of the words its cells
  show.

- The package build now leaves out the repository’s pre-commit
  configuration files.

## chef 0.4.4

- A
  [`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
  table in a self-contained page
  ([`rmarkdown::html_document`](https://pkgs.rstudio.com/rmarkdown/reference/html_document.html),
  [`bookdown::html_document2`](https://pkgs.rstudio.com/bookdown/reference/html_document2.html),
  the installed Get started vignette) now draws its filter, search and
  download icons
  ([\#111](https://github.com/NewGraphEnvironment/chef/issues/111)).
  Before, the filter and download icons showed as grey squares and the
  search box had no icon. If you cache a chunk that prints a
  [`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
  table, clear its cache, or it replays the old output.

## chef 0.4.3

- chef now installs lt from CRAN instead of GitHub, and needs lt 1.0 or
  later ([\#80](https://github.com/NewGraphEnvironment/chef/issues/80)).

## chef 0.4.2

- `citation("chef")` and `CITATION.cff` now give chef’s Zenodo DOI,
  `10.5281/zenodo.24839797`, which resolves to the latest release
  ([\#99](https://github.com/NewGraphEnvironment/chef/issues/99)).

## chef 0.4.1

- The test helper `rows_split()`, which refuses a printed PDF in which a
  table row splits across pages, now sees a split whichever words it
  moves: it balances the printed characters from each page boundary to
  the end of the table
  ([\#89](https://github.com/NewGraphEnvironment/chef/issues/89)). No
  exported function changes.

## chef 0.4.0

- [`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)
  adds no tip by default (`tip_flag = FALSE`): the old one told readers
  to click a sort arrow before scrolling, which a
  [`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
  table does not need. chef supplies no tip text either
  (`tip_text = NULL`): a report that wants a note passes it as
  `tip_text` and sets `tip_flag = TRUE`, and `tip_flag = TRUE` with no
  `tip_text` stops with an error.

## chef 0.3.1

- chef can now be cited: `citation("chef")` names New Graph Environment
  Ltd. as publisher and gives the installed version, and the repository
  carries a `CITATION.cff`, which GitHub shows as “Cite this
  repository”.

## chef 0.3.0

- The bundled example table is now 120 stream inventory sample sites
  (`fiss_sample_sites.csv`, 11 columns, from the BC Data Catalogue under
  the Open Government Licence – British Columbia), in place of the PSCIS
  crossings (`pscis_assessments.csv`), which the catalogue lists as
  Access Only. The examples, README and Get started article read it; the
  tests keep the PSCIS table as a fixture of their own, since they check
  chef’s estimates against browser measurements of those rows.

## chef 0.2.0

- `chf_dt()` is replaced by
  [`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md),
  which builds the interactive table with
  [lt](https://github.com/yihui/lt) instead of DT, now maintenance-only.
  Filters, the CSV download, frozen columns, the numbered caption and
  DT’s look (bold labels, ruled cells, shaded rows) carry over; the
  Excel button and dragging columns into another order are gone. In
  Shiny, use the new
  [`chf_lt_output()`](https://www.newgraphenvironment.com/chef/reference/chf_lt_output.md)
  with [`lt::render_lt()`](https://rdrr.io/pkg/lt/man/lt_output.html).
  lt is installed from GitHub until lt 0.6 is on CRAN.

## chef 0.1.0

- Initial release: define a table once and serve it to the paged PDF,
  the web book and Shiny, replacing `fpr::fpr_kable()` and
  staticimports’ `my_dt_table()` and `my_tab_caption()`.
