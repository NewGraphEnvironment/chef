# chef (development version)

* `chf_kable()` is the print table for the paged PDF and the web book, replacing `fpr::fpr_kable()` with the same arguments. It puts no scroll box in the paged PDF, where one prints only the table's first rows. It keeps each row on one page, because a row split across pages loses cells. It takes its type size from `chf_font()`, which reads `chef.font_paged` or `chef.font_web` in place of a global `font_set`. It writes HTML from the start, so `escape = FALSE` in `...` now passes HTML through, as `knitr::kable()` documents.
* `chf_output()` reads from the knit whether it is rendering the paged PDF, the web book or a Shiny app, in place of a report's own `gitbook_on` switch.
