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
# Ranges a channel survey plausibly holds; a site with a measurement outside them is left out.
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

# The names a report prints.
shown_names <- function(t) {
  names(t) <- gsub("_", " ", tolower(names(t)))
  t
}

# Long cells: the shortest comment at or over 600 characters, the median of those, and the
# longest up to 1,500, about the PSCIS table's longest (1,495), so its row fits a page at 9 px.
# The rest: the first sites by id with a comment under 600 characters.
pick <- function(x) {
  n_char <- nchar(x$SITE_COMMENTS)
  long <- which(n_char >= 600 & n_char <= 1500)
  stopifnot(length(long) >= 3)
  long <- long[order(n_char[long])]
  pick_long <- unique(long[c(1, ceiling(length(long) / 2), length(long))])
  pick_rest <- head(which(n_char < 600), 120 - length(pick_long))
  t <- x[sort(c(pick_rest, pick_long)), ]
  rownames(t) <- NULL
  t
}

# The committed table was picked without rows that have no word of their own beyond the next row's
# and the header's: the figures' split check then read words, and could not see such a row split. It
# left out one site, 18597. The check reads every character since #89 and needs no such rule, which
# stays because without it a run would pick another table.
cols_text_fiss <- c("gazetted name", "dominant bed material", "channel pattern", "site comments")
split_tokens <- function(x) {
  t <- unlist(strsplit(tolower(x[!is.na(x)]), "[^a-z0-9]+"))
  unique(t[nchar(t) >= 3])
}
rows_split_blind <- function(tab, cols_text = cols_text_fiss) {
  rt <- lapply(seq_len(nrow(tab)), function(i) split_tokens(unlist(tab[i, cols_text])))
  ht <- split_tokens(names(tab))
  # The last row is followed by no row, so only the header can hide it.
  nxt <- function(i) if (i < length(rt)) rt[[i + 1L]] else character()
  which(vapply(seq_along(rt), function(i) length(setdiff(rt[[i]], c(nxt(i), ht))) == 0L, TRUE))
}
repeat {
  tab <- pick(x)
  blind <- rows_split_blind(shown_names(tab))
  if (!length(blind)) break
  x <- x[!x$STREAM_SAMPLE_SITE_ID %in% tab$STREAM_SAMPLE_SITE_ID[blind], ]
}
tab$SURVEY_DATE <- format(tab$SURVEY_DATE, "%Y-%m-%d")

# The checks run on the file as a reader gets it, read back the way the examples read it: the
# widths chf_font()'s documentation states are the header with its widest row, which chf_kable()
# warns on, since paged.js lays a table out a page at a time.
tmp <- tempfile(fileext = ".csv")
utils::write.csv(tab, tmp, row.names = FALSE, na = "", fileEncoding = "UTF-8")
shown <- shown_names(utils::read.csv(tmp, na.strings = "", check.names = FALSE, encoding = "UTF-8"))
stopifnot(
  nrow(shown) == 120, ncol(shown) == 11, !anyNA(shown),
  sum(nchar(shown[["site comments"]]) >= 600) == 3,
  !length(rows_split_blind(shown))
)
width <- function(font) chf_kable_width(knitr::kable(shown, format = "html"), font)[["page"]]
stopifnot(width(9) < 589, width(12) > 589)
stopifnot(file.copy(tmp, dst, overwrite = TRUE))
cat(
  "rows:", nrow(tab), " columns:", ncol(tab),
  " long comments (chars):", paste(sort(nchar(shown[["site comments"]]))[118:120], collapse = ", "),
  " surveyed:", paste(range(tab$SURVEY_DATE), collapse = " to "),
  " width at 9 / 12 px:", round(width(9), 1), "/", round(width(12), 1),
  " retrieved:", format(Sys.time(), "%Y-%m-%d", tz = "UTC"), "\n"
)
