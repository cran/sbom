## -----------------------------------------------------------------------------
library(sbom)


## -----------------------------------------------------------------------------
x <- sbom_package(
  system.file("DESCRIPTION", package = "sbom"),
  system = FALSE,
  timestamp = as.POSIXct("2026-01-01", tz = "UTC")
)
x


## -----------------------------------------------------------------------------
summary(x)


## -----------------------------------------------------------------------------
sbom_tree(x, max_depth = 1)


## -----------------------------------------------------------------------------
comps <- sbom_components(x)
knitr::kable(comps[, c("name", "version", "ecosystem", "scope", "license_spdx", "evidence")])


## -----------------------------------------------------------------------------
head(sbom_dependencies(x))


## -----------------------------------------------------------------------------
knitr::kable(sbom_issues(x)[, c("severity", "code", "message")])


## -----------------------------------------------------------------------------
path <- file.path(tempdir(), "sbom.cdx.json")
write_sbom(x, path)
cat(head(readLines(path), 12), sep = "\n")


## -----------------------------------------------------------------------------
write_sbom(x, file.path(tempdir(), "sbom-old.json"), format = "spdx-json", version = "2.2")


## -----------------------------------------------------------------------------
out <- file.path(tempdir(), "sbom-all")
write_sbom(x, out, format = "all")
list.files(out)


## -----------------------------------------------------------------------------
knitr::kable(sbom_formats()[, c("format", "name", "extension", "versions", "default_version")])

