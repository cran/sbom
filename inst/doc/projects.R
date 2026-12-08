## -----------------------------------------------------------------------------
library(sbom)
ts <- as.POSIXct("2026-01-01", tz = "UTC")
sbom_example()


## -----------------------------------------------------------------------------
proj <- sbom_example("analysis", copy = TRUE)
list.files(proj)
writeLines(readLines(file.path(proj, "analysis.R")))


## -----------------------------------------------------------------------------
x <- sbom(proj, system = FALSE, timestamp = ts)
sbom_tree(x)
knitr::kable(sbom_issues(x)[, c("severity", "code", "message")])


## -----------------------------------------------------------------------------
x$metadata$inputs$kind


## -----------------------------------------------------------------------------
lib <- sbom_example("library")
y <- sbom_renv(file.path(proj, "renv.lock"), library = lib, system = FALSE, timestamp = ts)
knitr::kable(sbom_issues(y)[, c("code", "message")])


## -----------------------------------------------------------------------------
invisible(file.copy(sbom_example("analysis-manifest.json"), file.path(proj, "manifest.json")))
m <- sbom_rsconnect(file.path(proj, "manifest.json"), system = FALSE, timestamp = ts)
sbom_tree(m)


## -----------------------------------------------------------------------------
x <- sbom(proj, system = FALSE, timestamp = ts)
sbom_issues(x)$message[startsWith(sbom_issues(x)$code, "drift-")]


## -----------------------------------------------------------------------------
app <- sbom_example("shiny-app")
list.files(app, recursive = TRUE)
writeLines(readLines(file.path(app, "app.R")))
s <- sbom_shiny(app, lib = character(), system = FALSE, timestamp = ts)
sbom_tree(s)


## -----------------------------------------------------------------------------
#| eval: false
# sbom_shiny(app, evaluate_ui = TRUE)


## -----------------------------------------------------------------------------
nixproj <- sbom_example("nix-project")
writeLines(readLines(file.path(nixproj, "default.nix")))
n <- sbom_nix(file.path(nixproj, "default.nix"), nix = FALSE, system = FALSE, timestamp = ts)
sbom_tree(n)


## -----------------------------------------------------------------------------
packages <- sbom_example("PACKAGES")
writeLines(readLines(packages))
n <- sbom_nix(file.path(nixproj, "default.nix"), nix = FALSE, system = FALSE,
  timestamp = ts, snapshot = packages)
sbom_tree(n)


## -----------------------------------------------------------------------------
#| eval: false
# # Downloads the CRAN snapshot for 2024-10-01 from Posit Package Manager.
# sbom_nix("default.nix", nix = FALSE, snapshot = "ppm")


## -----------------------------------------------------------------------------
sbom_tree(sbom_installed(lib = lib, system = FALSE, timestamp = ts))


## -----------------------------------------------------------------------------
suite <- sbom(
  c(proj, app, file.path(sbom_example("study"), "renv.lock")),
  name = "research", version = "2026.1",
  system = FALSE, timestamp = ts, lib = character()
)
sbom_tree(suite, max_depth = 2)


## -----------------------------------------------------------------------------
#| eval: false
# z <- sbom_installed("xml2")
# sbom_tree(z)

