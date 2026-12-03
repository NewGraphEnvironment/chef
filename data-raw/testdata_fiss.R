# Build the package's example table from FISS stream inventory sample sites (#88).
#
# Public data: Stream Inventory Sample Sites, BC Data Catalogue, record
# e616864b-8991-42d1-a2f9-4d4402c32be8 (WHSE_FISH.FISS_STREAM_SAMPLE_SITES_SP), under the Open
# Government Licence - British Columbia. Fetched once here and committed as
# inst/testdata/fiss_sample_sites.csv, so the examples, README and article need no network.
#
# The table has to be long (several letter pages), wide (11 columns, so text wraps) and carry
# free-text cells of 600 characters or more, while fitting the paged PDF's text block at chef's
# default 9 px and not at 12 px, as chf_font()'s documentation says. All 13 columns of #88's
# first draft need 603 px or more at 9 px against 589, so AGENCY_NAME and WATER_TEMPERATURE are
# left out.
#
# Usage, from the repo root (it loads the source tree, for chf_kable_width()):
#   Rscript data-raw/testdata_fiss.R

dst <- "inst/testdata/fiss_sample_sites.csv"
stopifnot(file.exists("DESCRIPTION"), dir.exists(dirname(dst)))
pkgload::load_all(".", quiet = TRUE)

cols_keep <- c(
  "STREAM_SAMPLE_SITE_ID", "GAZETTED_NAME", "SURVEY_DATE", "SURVEYED_LENGTH", "CHANNEL_WIDTH",
  "WETTED_WIDTH", "GRADIENT", "POOL_DEPTH", "DOMINANT_BED_MATERIAL", "CHANNEL_PATTERN",
  "SITE_COMMENTS"
)
# AGENCY_NAME is read to leave out the package author's own surveys, then dropped.
raw <- bcdata::bcdc_query_geodata("e616864b-8991-42d1-a2f9-4d4402c32be8") |>
  bcdata::select(dplyr::all_of(c(cols_keep, "AGENCY_NAME"))) |>
  bcdata::collect() |>
  sf::st_drop_geometry() |>
  as.data.frame()
stopifnot(all(c(cols_keep, "AGENCY_NAME") %in% names(raw)), !anyDuplicated(raw$STREAM_SAMPLE_SITE_ID))

# The catalogue writes line breaks as CRLF; read.csv() drops the CR, so count what a reader sees.
raw$SITE_COMMENTS <- gsub("\r\n?", "\n", raw$SITE_COMMENTS)
com <- raw$SITE_COMMENTS
longest_word <- vapply(strsplit(ifelse(is.na(com), "", com), "[[:space:]]+"),
                       function(w) max(c(0L, nchar(w))), 1L)
# A measurement outside these ranges is one of the layer's placeholders (99999, 999, -1).
in_range <- function(v, lo, hi) !is.na(v) & v >= lo & v <= hi
keep <- stats::complete.cases(raw[, cols_keep]) &
  nzchar(trimws(com)) &
  raw$SURVEY_DATE >= as.Date("1970-01-01") & raw$SURVEY_DATE <= Sys.Date() &
  in_range(raw$SURVEYED_LENGTH, 1, 5000) & in_range(raw$CHANNEL_WIDTH, 0.1, 500) &
  in_range(raw$WETTED_WIDTH, 0, 500) & in_range(raw$GRADIENT, 0, 100) &
  in_range(raw$POOL_DEPTH, 0, 20) &
  # A URL is one unbreakable token, which tests something other than long text, and an email
  # address names a person; a word over 30 characters is the same unbreakable token.
  !grepl("https?://|www[.]", com, ignore.case = TRUE) &
  !grepl("[[:alnum:]._-]+@[[:alnum:]-]+[.][[:alpha:]]", com) &
  longest_word <= 30 &
  !grepl("new graph", raw$AGENCY_NAME, ignore.case = TRUE)
keep[is.na(keep)] <- FALSE
x <- raw[keep, cols_keep]
x <- x[order(x$STREAM_SAMPLE_SITE_ID), ]
# A site that repeats an earlier one in every column but its id reads as the same row twice, and
# its words cannot tell a split between the two (rows_split() in tests/testthat/helper-render.R).
x <- x[!duplicated(x[, setdiff(cols_keep, "STREAM_SAMPLE_SITE_ID")]), ]
n_char <- nchar(x$SITE_COMMENTS)

# Long cells: the shortest comment at or over 600 characters, the median of those, and the
# longest up to 1,500, about the PSCIS table's longest (1,495), so its row fits a page at 9 px.
long <- which(n_char >= 600 & n_char <= 1500)
stopifnot(length(long) >= 3)
long <- long[order(n_char[long])]
pick_long <- unique(long[c(1, ceiling(length(long) / 2), length(long))])

# The rest: the first sites by id with a comment under 600 characters.
pick_rest <- head(which(n_char < 600), 120 - length(pick_long))
tab <- x[sort(c(pick_rest, pick_long)), ]
rownames(tab) <- NULL
tab$SURVEY_DATE <- format(tab$SURVEY_DATE, "%Y-%m-%d")

# The checks run on the file as a reader gets it, read back the way the examples read it: the
# widths chf_font()'s documentation states are the header with its widest row, which chf_kable()
# warns on, since paged.js lays a table out a page at a time.
tmp <- tempfile(fileext = ".csv")
utils::write.csv(tab, tmp, row.names = FALSE, na = "", fileEncoding = "UTF-8")
shown <- utils::read.csv(tmp, na.strings = "", check.names = FALSE, encoding = "UTF-8")
stopifnot(
  nrow(shown) == 120, ncol(shown) == 11, !anyNA(shown),
  !anyDuplicated(shown[, setdiff(cols_keep, "STREAM_SAMPLE_SITE_ID")]),
  sum(nchar(shown$SITE_COMMENTS) >= 600) == 3
)
names(shown) <- gsub("_", " ", tolower(names(shown)))
width <- function(font) chf_kable_width(knitr::kable(shown, format = "html"), font)[["page"]]
stopifnot(width(9) < 589, width(12) > 589)
stopifnot(file.copy(tmp, dst, overwrite = TRUE))
cat(
  "rows:", nrow(tab), " columns:", ncol(tab),
  " long comments (chars):", paste(sort(nchar(tab$SITE_COMMENTS))[118:120], collapse = ", "),
  " surveyed:", paste(range(tab$SURVEY_DATE), collapse = " to "),
  " width at 9 / 12 px:", round(width(9), 1), "/", round(width(12), 1),
  " retrieved:", format(Sys.time(), "%Y-%m-%d", tz = "UTC"), "\n"
)
