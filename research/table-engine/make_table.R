# Build the test table for the engine comparison (chef#1).
#
# Public data: PSCIS stream crossing assessments, BC Data Catalogue layer
# WHSE_FISH.PSCIS_ASSESSMENT_SVW, Open Government Licence - British Columbia.
# Fetched once here and committed as table.csv, so a render needs no network.
#
# The table has to be long (several letter pages), wide (13 columns, so text
# wraps) and carry real free-text cells of 600 characters or more, the size of
# cell that has hung pagedown::chrome_print in a report.
#
# Usage, from the repo root:
#   Rscript research/table-engine/make_table.R

dir_out <- "research/table-engine"
stopifnot(dir.exists(dir_out))

since <- "2019-01-01"
raw <- bcdata::bcdc_query_geodata("WHSE_FISH.PSCIS_ASSESSMENT_SVW") |>
  bcdata::filter(ASSESSMENT_DATE > since) |>
  bcdata::collect() |>
  sf::st_drop_geometry()

cols_keep <- c(
  "STREAM_CROSSING_ID", "STREAM_NAME", "ROAD_NAME", "ASSESSMENT_DATE",
  "CROSSING_TYPE_DESC", "DIAMETER_OR_SPAN", "LENGTH_OR_WIDTH", "OUTLET_DROP",
  "CULVERT_SLOPE", "FINAL_SCORE", "BARRIER_RESULT_DESCRIPTION",
  "HABITAT_VALUE_DESC", "ASSESSMENT_COMMENT"
)
stopifnot(all(cols_keep %in% names(raw)))
x <- raw[order(raw$ASSESSMENT_ID), cols_keep]
# Drop comments that carry a URL: a URL is one unbreakable token far longer than any
# word, which would test something other than ordinary long text, and its path can
# name the organisation and project that filed the assessment.
x <- x[!grepl("https?://|www\\.", x$ASSESSMENT_COMMENT, ignore.case = TRUE), ]
x$ASSESSMENT_DATE <- format(as.Date(x$ASSESSMENT_DATE), "%Y-%m-%d")
n_char <- nchar(x$ASSESSMENT_COMMENT)
n_char[is.na(n_char)] <- 0L

# Long cells: the shortest comment at or over 600 characters (the size in the
# report that hung), the median of those, and the longest.
long <- which(n_char >= 600)
stopifnot(length(long) >= 3)
long <- long[order(n_char[long])]
pick_long <- unique(long[c(1, ceiling(length(long) / 2), length(long))])

# The rest: the first assessments by id with a comment under 600 characters,
# so the table is otherwise ordinary.
pick_rest <- head(setdiff(which(n_char < 600), pick_long), 120 - length(pick_long))
tab <- x[sort(c(pick_rest, pick_long)), ]
rownames(tab) <- NULL

longest_word <- max(nchar(unlist(strsplit(tab$ASSESSMENT_COMMENT[!is.na(tab$ASSESSMENT_COMMENT)], "\\s+"))))
stopifnot(
  nrow(tab) == 120,
  longest_word <= 30,
  sum(nchar(tab$ASSESSMENT_COMMENT) >= 600, na.rm = TRUE) == length(pick_long)
)

utils::write.csv(tab, file.path(dir_out, "table.csv"), row.names = FALSE, na = "", fileEncoding = "UTF-8")
cat(
  "rows:", nrow(tab), " columns:", ncol(tab),
  " long comments (chars):", paste(sort(nchar(tab$ASSESSMENT_COMMENT[nchar(tab$ASSESSMENT_COMMENT) >= 600])), collapse = ", "),
  " longest word in a comment:", longest_word,
  " retrieved:", format(Sys.time(), "%Y-%m-%d", tz = "UTC"), "\n"
)
