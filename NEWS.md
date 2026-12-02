# chef (development version)

* `chf_dt()` is replaced by `chf_lt()`, which builds the interactive table with [lt](https://github.com/yihui/lt) instead of DT, now maintenance-only. Filters, the CSV download, frozen columns, the numbered caption and DT's look (bold labels, ruled cells, shaded rows) carry over; the Excel button and dragging columns into another order are gone. In Shiny, use the new `chf_lt_output()` with `lt::render_lt()`. lt is installed from GitHub until lt 0.6 is on CRAN.

# chef 0.1.0

* Initial release: define a table once and serve it to the paged PDF, the web book and Shiny, replacing `fpr::fpr_kable()` and staticimports' `my_dt_table()` and `my_tab_caption()`.
