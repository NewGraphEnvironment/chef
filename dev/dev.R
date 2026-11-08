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

# 7. Dependencies: none yet. The engine (gt, flextable or kableExtra) is chosen by the
#    first issue's render test, and its imports follow from that choice.

# 8. Build
devtools::document()
devtools::check()
