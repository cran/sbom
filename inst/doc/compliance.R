## -----------------------------------------------------------------------------
library(sbom)
ts <- as.POSIXct("2026-01-01", tz = "UTC")
study <- sbom_example("study", copy = TRUE)
list.files(study)
writeLines(readLines(file.path(study, "renv.lock")))


## -----------------------------------------------------------------------------
x <- sbom(study, system = FALSE, timestamp = ts)
knitr::kable(sbom_issues(x)[, c("ref", "severity", "code", "message")])


## -----------------------------------------------------------------------------
cdx <- file.path(tempdir(), "study.cdx.json")
write_sbom(x, cdx)
jsonlite::fromJSON(cdx)$metadata$properties$value


## -----------------------------------------------------------------------------
validate_sbom(x)


## -----------------------------------------------------------------------------
overrides <- file.path(study, "sbom-overrides.csv")
invisible(file.copy(sbom_example("study-overrides.csv"), overrides))
knitr::kable(read.csv(overrides))

y <- sbom(study, system = FALSE, timestamp = ts, author = "Jo Reviewer")
knitr::kable(sbom_issues(y)[, c("code", "message")])
validate_sbom(y)


## -----------------------------------------------------------------------------
a <- write_sbom(y, file.path(tempdir(), "a.cdx.json"))
b <- write_sbom(sbom(study, system = FALSE, timestamp = ts, author = "Jo Reviewer"),
  file.path(tempdir(), "b.cdx.json"))
unname(tools::md5sum(c(a, b)))


## -----------------------------------------------------------------------------
old <- Sys.getenv("SOURCE_DATE_EPOCH", unset = NA)
Sys.setenv(SOURCE_DATE_EPOCH = "1767225600")
z <- sbom(study, system = FALSE, author = "Jo Reviewer")
z$metadata$timestamp
grep("SOURCE_DATE_EPOCH", z$metadata$notes, value = TRUE)
if (is.na(old)) Sys.unsetenv("SOURCE_DATE_EPOCH") else Sys.setenv(SOURCE_DATE_EPOCH = old)


## -----------------------------------------------------------------------------
csv <- write_sbom(y, file.path(tempdir(), "study.csv"))
inventory <- read.csv(csv, fileEncoding = "UTF-8-BOM")
knitr::kable(inventory[, c("name", "version", "license", "supplier", "asserted")])


## -----------------------------------------------------------------------------
#| eval: false
# sbom(study, advisories = TRUE)


## -----------------------------------------------------------------------------
all_zip <- sbom_example("osv-all.zip")
adv <- sbom(study, system = FALSE, timestamp = ts, author = "Jo Reviewer",
  advisories = all_zip)
adv
knitr::kable(sbom_advisories(adv)[, c("id", "name", "version", "fixed", "summary")])


## -----------------------------------------------------------------------------
sbom_issues(adv)$message[startsWith(sbom_issues(adv)$code, "advisories-")]


## -----------------------------------------------------------------------------
grep("advisory", y$metadata$notes, value = TRUE)


## -----------------------------------------------------------------------------
broken <- file.path(tempdir(), "broken.zip")
writeLines("not a zip file", broken)
w <- sbom(study, system = FALSE, timestamp = ts, author = "Jo Reviewer",
  advisories = broken, advisories_on_error = "continue")
sbom_issues(w)$message[sbom_issues(w)$code == "advisories-unavailable"]

