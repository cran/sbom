## -----------------------------------------------------------------------------
library(sbom)
ts <- as.POSIXct("2026-01-01", tz = "UTC")
x <- sbom_package(system.file("DESCRIPTION", package = "sbom"), system = FALSE, timestamp = ts)
out <- file.path(tempdir(), "formats")
write_sbom(x, out, format = "all")


## -----------------------------------------------------------------------------
mystery <- file.path(tempdir(), "sbom-final-v2.txt")
file.copy(file.path(out, "sbom-0.1.0.spdx"), mystery)
y <- read_sbom(mystery)
y
y$metadata$notes[1]


## -----------------------------------------------------------------------------
other <- sbom_example("dashboard.cdx.json")
writeLines(readLines(other))
d <- read_sbom(other)
sbom_tree(d)
knitr::kable(sbom_components(d)[, c("name", "version", "ecosystem", "license_spdx", "purl")])


## -----------------------------------------------------------------------------
v <- validate_sbom(other)
v


## -----------------------------------------------------------------------------
knitr::kable(as.data.frame(v))


## -----------------------------------------------------------------------------
validate_sbom(other, profile = "none")$status


## -----------------------------------------------------------------------------
files <- list.files(out, full.names = TRUE)
# SPDX YAML can only be read with the yaml package.
if (!requireNamespace("yaml", quietly = TRUE)) files <- files[!endsWith(files, ".yaml")]
status <- vapply(files, function(f) validate_sbom(f, profile = "none")$status, "")
knitr::kable(data.frame(file = basename(files), status = unname(status)))


## -----------------------------------------------------------------------------
validate_sbom(file.path(out, "sbom-0.1.0.cdx.json"))


## -----------------------------------------------------------------------------
validate_sbom(file.path(out, "sbom-0.1.0.swidtag"))


## -----------------------------------------------------------------------------
#| eval: false
# old <- options(sbom.swid_xsd = "path/to/schema.xsd")
# validate_sbom("sbom-0.1.0.swidtag")
# options(old)


## -----------------------------------------------------------------------------
res <- tryCatch(
  validate_sbom(other, error_on = "error"),
  sbom_validation_error = function(e) e
)
class(res)
nrow(as.data.frame(res$validation))


## -----------------------------------------------------------------------------
before <- sbom_renv(file.path(sbom_example("report-before"), "renv.lock"),
  system = FALSE, timestamp = ts)
after <- sbom_renv(file.path(sbom_example("report-after"), "renv.lock"),
  system = FALSE, timestamp = ts)
sbom_diff(before, after)


## -----------------------------------------------------------------------------
spdx <- file.path(tempdir(), "after.spdx.json")
write_sbom(after, spdx)
sbom_diff(after, read_sbom(spdx))

