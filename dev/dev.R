# Package setup tracking
# Run these interactively — they are NOT idempotent

# 1. Package scaffold
usethis::create_package(".", open = FALSE)
usethis::use_mit_license("New Graph Environment Ltd.")

# 2. Testing
usethis::use_testthat(edition = 3)

# 3. Documentation site: _pkgdown.yml only. No pkgdown workflow and no GitHub Pages
#    while the repo is private, because Pages from a private repo can still serve publicly.
#    Copy soul's templates/pkgdown.yaml and turn Pages on when chef goes public.
usethis::use_pkgdown()

# 4. Dev and data-raw directories
usethis::use_directory("dev")
usethis::use_directory("data-raw")

# 5. Hex sticker (reads package name from DESCRIPTION — zero edits needed)
source("data-raw/make_hexsticker.R")

# 6. CI: soul's templates/R-CMD-check.yaml, a caller of NewGraphEnvironment/flows,
#    copied to .github/workflows/

# 7. Dependencies: the engine is kableExtra for print and DT for the web and Shiny
#    (research/table-engine.md). Add each import with the function that first needs it.
#    chf_output() (#6): knitr, with the packages its render tests use in Suggests.
usethis::use_package("knitr")
for (p in c("bookdown", "pagedown", "rmarkdown", "shiny", "withr")) usethis::use_package(p, "Suggests")
usethis::use_package("testthat", "Suggests", min_version = "3.2.0")
#    chf_kable() and chf_font() (#7): kableExtra, and htmltools for the print stylesheet,
#    with pdftools and xml2 in Suggests for the render tests that read the outputs back.
usethis::use_package("kableExtra")
usethis::use_package("htmltools")
for (p in c("pdftools", "xml2")) usethis::use_package(p, "Suggests")
#    Still to come: usethis::use_package("DT")

# 8. Build
devtools::document()
devtools::check()
