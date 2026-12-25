library(AutoLibR)
local({
  old <- options(AutoLibR.confirm = TRUE, AutoLibR.fav.dir = tempfile())
  on.exit(options(old))
  warnings <- character()
  collect <- function(x) withCallingHandlers(x, warning = function(w) {
    warnings <<- c(warnings, conditionMessage(w))
    invokeRestart("muffleWarning")
  })
  packages <- c("AutoLibRAbsentOne", "stats", "AutoLibRAbsentTwo", "utils")
  result <- collect(autolib(packages))
  stopifnot(identical(result, c("stats", "utils")), length(warnings) == 1L,
            grepl("AbsentOne", warnings), grepl("AbsentTwo", warnings),
            grepl("Not installed", warnings))
  fav.set(1, packages)
  stopifnot(!collect(fav.library(1, logical.return = TRUE)),
            length(warnings) == 2L, grepl("2/4", warnings[2]))
  plan <- AutoLibR:::repo_plan
  reason <- AutoLibR:::install_reason
  index <- function(repos, ...) matrix("a", 1, 1, dimnames = list(repos, "Package"))
  bio <- function() "bio"
  miss <- plan("other", "cran", index, bio)
  stopifnot(grepl("GitHub", reason("unavailable", miss)),
            !grepl("GitHub", reason("unavailable", plan("other", "cran", index, function() NULL))),
            identical(plan("bio", "cran", index, bio)$repos, c("cran", "bio")),
            grepl("locked", reason("00LOCK")),
            grepl("Network", reason("timeout")),
            grepl("permission", reason("permission denied")))
  offline <- function(...) { warning("timeout"); index(...) }
  partial <- suppressWarnings(plan("other", "cran", offline, bio))
  stopifnot(!grepl("GitHub", reason("timeout", partial)))
  before <- options("repos", "pkg.use_bioconductor")
  mock <- function(pkg, lib, ask, upgrade) {
    stopifnot(pkg == "example", lib == "target", !ask, !upgrade,
              identical(getOption("repos"), "local"), !getOption("pkg.use_bioconductor"))
    TRUE
  }
  stopifnot(AutoLibR:::install_one("example", "target", "local", TRUE, mock),
            identical(before, options("repos", "pkg.use_bioconductor")))
})
