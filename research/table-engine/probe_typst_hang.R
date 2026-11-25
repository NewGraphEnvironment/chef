# Where does the 7 pt rows-kept-whole render hang: in Quarto and knitr, or in Typst?
# (chef#3)
#
# Renders one configuration that timed out in the grid (kable_html, 7 pt, breakable
# figure, rows kept whole, full comments) with the Typst source kept and a 60 s limit;
# Quarto writes the .typ before it compiles. Then compiles that .typ alone with
# `quarto typst compile`, twice, each with a 120 s limit: as written, and with the one
# line that keeps rows whole removed. A timeout on the first compile and a clean second
# one place the hang in Typst, on that rule.
#
# Takes about three minutes and writes nothing into the repo. Usage, from the repo root:
#   Rscript research/table-engine/probe_typst_hang.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
quarto <- Sys.getenv("QUARTO", "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto")
stopifnot(file.exists(quarto))

run <- function(args, wd, timeout) {
  t0 <- Sys.time()
  r <- processx::run(quarto, args, wd = wd, timeout = timeout, error_on_status = FALSE, cleanup_tree = TRUE)
  data.frame(step = paste(args[1:2], collapse = " "), status = if (isTRUE(r$timeout)) "timeout" else
    if (identical(r$status, 0L)) "ok" else "error",
    secs = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1))
}

work <- tempfile("chef-hang-")
dir.create(work)
invisible(file.copy(file.path(dir_eng, c("table-engine.qmd", "table.csv")), work))
r_render <- run(c("render", "table-engine.qmd", "--to", "typst", "-P", "path:kable_html", "-P", "font_pt:7",
                  "-P", "breakable:true", "-P", "rowkeep:true", "-M", "keep-typ:true"), work, 60)
f_typ <- file.path(work, "table-engine.typ")
stopifnot(file.exists(f_typ))

typ <- readLines(f_typ)
keep <- which(typ == "#set table.cell(breakable: false)")
stopifnot(length(keep) == 1)
writeLines(typ[-keep], file.path(work, "no_keep.typ"))

res <- rbind(
  cbind(r_render, file = "table-engine.qmd"),
  cbind(run(c("typst", "compile", "table-engine.typ", "keep.pdf"), work, 120), file = "table-engine.typ"),
  cbind(run(c("typst", "compile", "no_keep.typ", "no_keep.pdf"), work, 120), file = "no_keep.typ")
)
print(res, row.names = FALSE)
