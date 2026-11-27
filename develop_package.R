# Development script for r2bids
# Run the parts you need, line by line (Cmd+Enter). Not part of the package (excluded in .Rbuildignore).


# ---- Part 1: Routine workflow (after every change) ---------------------------------------------

# Tools needed for development (run once, or to update them)
# install.packages(c("devtools", "testthat", "dplyr", "rmarkdown", "knitr", "pkgdown"))

library(devtools)

# 1) Update documentation (man/*.Rd) and NAMESPACE from the roxygen comments in R/   [Cmd+Shift+D]
devtools::document()

# 2) Load the current code without installing, to try functions interactively       [Cmd+Shift+L]
devtools::load_all()

# 3) Run the tests in tests/testthat/                                                [Cmd+Shift+T]
devtools::test()

# 4) Full check: builds the vignettes, runs all examples and tests (a few minutes)   [Cmd+Shift+E]
#    Should end with: 0 errors | 0 warnings | 0 notes
devtools::check()

# 5) Install the package including the vignettes, then read them.
#    Restart R afterwards (Cmd+Shift+F10), otherwise the old loaded copy clashes with the new one
#    ("lazy-load database ... is corrupt"). For steps 1-4, installing is not needed.
devtools::install(build_vignettes = TRUE)
library(r2bids)
browseVignettes("r2bids")


# ---- Part 2: Before a release ---------------------------------------------------------------------

# Update the version in DESCRIPTION first (e.g. 0.0.3 -> 0.1.0), then:

# Re-knit README.md from README.Rmd
devtools::build_readme()

# Update the website in docs/
pkgdown::build_site()

# Then in the terminal (Xaver commits, tags and pushes himself):
#   git status
#   git add ...
#   git commit -m "..."
#   git tag -a v0.1.0 -m "..."
#   git push && git push origin v0.1.0


# ---- Part 3: Adding new things -------------------------------------------------------------------

# usethis::use_r("my_function")            # new file in R/ for a function (or a data documentation)
# usethis::use_test("my_function")         # matching test file in tests/testthat/
# usethis::use_vignette("D_My_vignette")   # new vignette in vignettes/
# usethis::use_data(MyData)                # save a data set from the workspace to data/MyData.rda
#                                          # (or save() several objects into one .rda, as for B082Data)


# ---- Part 4: Hex sticker (only when the logo changes) ----------------------------------------------

# library(hexSticker)
# imgurl <- "logo/bids_brain_grey.png"
# sticker(imgurl, package = "r2bids", s_x = 1, s_y = 1, s_width = 0.75, h_fill = "white",
#         p_size = 40, p_y = 1, p_color = "blue", p_family = "sans", p_fontface = "bold",
#         url = "xaverfuchs.github.io/r2bids", u_size = 5, u_color = "blue",
#         h_color = "blue",
#         white_around_sticker = TRUE,
#         filename = "logo/logoimg.png")
# usethis::use_logo(img = "logo/logoimg.png")


# ---- Part 5: One-time setup (already done, kept for reference) --------------------------------------

# create_package("/Users/b1082752/Library/Mobile Documents/com~apple~CloudDocs/WORK TEMP/12_openscience/r2bids")
# use_readme_rmd()
# usethis::use_pkgdown()
# use_git_config(user.name = "xaverfuchs", user.email = "xfuchs@gmx.de")
# usethis::use_github()
# usethis::use_pkgdown_github_pages()   # did not work, website is built locally into docs/ instead
#
# GitHub sign-in: git needs a personal access token instead of a password (once, saved in the Mac keychain):
# usethis::create_github_token()   # create the token on GitHub
# gitcreds::gitcreds_set()          # save it
