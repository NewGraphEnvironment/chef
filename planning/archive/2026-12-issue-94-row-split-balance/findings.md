# Findings — Backlog move 11: a row-split check that sees any moved line (#94)

## Issue context

**If we do it:** the print tests and the paged figures' build count every row that splits across pages, so the Get started article's promise that the build stops on a split holds for any table. **If we never do:** a split that moves only words the next row shares, or only header words, passes every check, and a figure could print with a row cut in two.

Section 14 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 11, and places it nowhere in `planning/backlog.md`.

## Batch 14: A row-split check that sees any moved line

**Why here:** one helper, `rows_split()` in `tests/testthat/helper-render.R`, which every print test, the paged figures' build (`data-raw/vignette_paged.R`) and the example table's build (`data-raw/testdata_fiss.R`) read.

**Touches:** `tests/testthat/helper-render.R`, `tests/testthat/test-chf_kable.R`, `data-raw/testdata_fiss.R`, `data-raw/vignette_paged.R`, `research/table-engine/probe_caption_low.R` (only if the signature changes); only if the example table's pick changes, `inst/testdata/fiss_sample_sites.csv`, `inst/testdata/README.md`, `vignettes/figures/paged-1.png`, `vignettes/figures/paged-2.png`, `vignettes/figures/paged-provenance.dcf` and `man/figures/README-paged.png`. `research/table-engine/check_outputs.R` keeps its copy of the old rule (#78).

**Decided at the gate:** whether `rows_split_blind()` stays as the pick filter in `data-raw/testdata_fiss.R` (dropping it re-picks the example table from a live catalogue read, which changes the bundled table, its README's retrieval date and the paged figures); what the band above a table page's first id holds on the print tests' PDFs, measured before the rule changes and recorded in this move's findings.

| issue | title |
|---|---|
| #89 | rows_split() misses a split that moves only words the next row shares |


## Member #89, as read on 2026-12-17

Its direction: count a split whenever any token printed above the first id of a table page, below
the top margin, is not a header token; check first that only the repeated header prints there. No
comments on either issue.

## What the band above a page's first id holds (measured 2026-12-17, macOS, chef at b7e98b3)

Prints by `render_chf_kable()`: the 120-row PSCIS table, the low table of the #34 test, and the
example table as `data-raw/vignette_paged.R` prints it. Letter pages, 792 pt; pdftools 3.9.1
(poppler 26.08.0), pagedown 0.25.

- **Not only the header.** Cells are vertically centred, so the first row's upper lines print above
  its id. PSCIS page 4, unsplit: the header, then "Open Tsikwustum Adams". Example table page 4:
  "FITZSTUBBS", "2000-", "Irregular", "CHANNEL: the bank shape...". Every continuation page of both
  long tables held more than the header (13 of 13, 10 of 10), and the low table's one.
- **A page with no id** did not occur in the unsplit prints. In a print with rows allowed to break,
  the last PSCIS page has none and its region ends at "After the table:", as assumed.
- **Margins.** The running head sits above the top margin. The page number at the foot (y 745 on a
  792 pt page) is inside a region with no lower bound, so the new rule needs the bottom margin too.

## The character balance (prototype, same PDFs)

For each boundary, the characters printed from the next page to the table's end, less one header a
page, less the rows after the last id printed before the boundary:

| print | boundaries | off |
|---|---|---|
| PSCIS, 120 rows | 13 | 0 at each |
| low table | 1 | 0 |
| example table | 10 | 0 at each |
| PSCIS, rows allowed to break | 13 | 13 off, 20 to 617 characters (old rule: 9) |
| example table, rows allowed to break | 12 | 12 off (old rule: 9) |

With rows allowed to break, the earliest boundaries are off by one constant (85 characters in the
PSCIS print): text a split row lost, carried back to every boundary before it.

**First table page:** on all five prints exactly one height on the page has below it exactly the
header and the page's rows (0 off). With the page's last line taken away the closest height is 9 to
36 characters off.

**Planted splits** at all 23 boundaries of the two long unsplit prints (13 PSCIS, 10 example):

| moved to the next page | current rule sees | balance sees |
|---|---|---|
| the page's last printed line | 17 of 23 | 23 of 23 |
| a lone header word ("width"), added | 0 of 23 | 23 of 23 |
| a lone digit, added | 0 of 23 | 23 of 23 |

One of the six missed lines is the case #89 names, on the published figure's own print: the example
table's page 9 ends in "conductivity <10ms", which the next row also carries.

## Prototype

```r
cc <- function(x) { x <- unlist(strsplit(gsub("\\s","",paste(x,collapse=""),perl=TRUE),"")); table(x) }
sub <- function(a,b,s=1) { k <- union(names(a),names(b)); v <- setNames(numeric(length(k)),k); v[names(a)] <- a; v[names(b)] <- v[names(b)]+s*b; v }
new_split <- function(pdf, tab, id) {
  k <- xml2::read_html(as.character(knitr::kable(tab, format="html", row.names=FALSE)))
  cells <- function(x) xml2::xml_text(xml2::xml_find_all(x,"./td|./th"))
  hd <- cc(cells(xml2::xml_find_first(k,"//thead/tr"))); rows <- lapply(xml2::xml_find_all(k,"//tbody/tr"), function(r) cc(cells(r)))
  ids <- as.character(tab[[id]]); W <- pdftools::pdf_data(pdf); H <- pdftools::pdf_pagesize(pdf)$height; m <- 30/25.4*72
  left <- min(unlist(lapply(W,function(w) w$x[w$text %in% ids])))+80
  on <- lapply(W,function(w) match(w$text[w$text %in% ids & w$x<=left],ids))
  first <- min(which(lengths(on)>0))
  aft <- lapply(W,function(w){n<-nrow(w); i<-which(w$text=="After"); i<-i[i+2<=n]; i<-i[w$text[i+1]=="the"&w$text[i+2]=="table:"]; if(length(i)) w$y[i[1]] else NA})
  end <- max(which(!is.na(unlist(aft))))
  D <- NULL; acc <- numeric(0)
  for (q in end:(first+1)) { w <- W[[q]]; w <- w[w$y>m & w$y<H[q]-m,]; if (q==end) w <- w[w$y<aft[[q]],]
    if (nrow(w)) acc <- sub(sub(acc,cc(w$text)),hd,-1)
    done <- max(unlist(on[seq_len(q-1)])); rest <- if (done<length(rows)) rows[(done+1):length(rows)] else list()
    d <- acc; for (r in rest) d <- sub(d,r,-1); d <- d[d!=0]
    D <- c(D, length(d) > 0) }
  sum(D)
}
```

`sub` should be renamed, as it masks `base::sub()`. It does not yet hold the first-page balance, the
stops, the folding of pandoc's characters, or the one-page case (it errors there): Phase 1 lists each
difference, and where the two disagree the plan is right.

## The example table's pick filter

`rows_split_blind()` has one caller, `data-raw/testdata_fiss.R`. When the table was built
(2026-12-03) it took out one row, site 18597, so dropping it changes the pick. The build reads the
live catalogue, so a new pick also takes in whatever has changed there since.

## Installed packages

The stale-package check lists nothing this work loads: chef itself is loaded from the source tree.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The prototype on a one-page table: "result would be too long a vector" | Loop only when the table's last page is after its first (plan review, finding 3) |
| A row subset of the PSCIS table does not balance against the long print's first page | `kable()` sets decimals per column over the whole table (1.00 against 1.0); the one-page test prints its own five rows |
