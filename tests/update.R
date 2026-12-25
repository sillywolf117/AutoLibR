library(AutoLibR)
local({
  root <- tempfile()
  old <- options(AutoLibR.fav.dir = root)
  on.exit({ options(old); unlink(root, recursive = TRUE) })
  fails <- function(x) inherits(try(force(x), silent = TRUE), "try-error")
  fav.set(1, c("stats", "utils"))
  path <- fav.path(1)
  before <- readLines(path)
  stopifnot(fails(fav.update(1, function() FALSE)), identical(before, readLines(path)))
  fav.update(1, function() is.numeric(stats::median(1:3)))
  after <- readLines(path)
  stopifnot(startsWith(after[1], "# library "), fav.library(1, logical.return = TRUE))
  stopifnot(fails(fav.update(1, function() stop("broken"))),
            identical(after, readLines(path)))
  fav.restore(1)
  fav.set("test", "MASS")
  if (requireNamespace("MASS", quietly = TRUE)) {
    stopifnot(package_version(fav.versions("test")[["MASS"]]) == packageVersion("MASS"))
    out <- tempfile()
    fav.export("test", out)
    fav.import(out, "copied")
    stopifnot(identical(fav.versions("test"), fav.versions("copied")))
    original <- readLines(fav.path("test"))
    stopifnot(fails(AutoLibR:::stage_fav("test", NULL, FALSE,
              installer = function(pkgs, dir) stop("install failed"))),
              identical(original, readLines(fav.path("test"))))
    copy_pkg <- function(pkgs, dir) {
      stopifnot(file.copy(find.package("MASS"), dir, recursive = TRUE))
    }
    AutoLibR:::stage_fav("test", NULL, TRUE, installer = copy_pkg)
    stopifnot(package_version(fav.versions("test")[["MASS"]]) == packageVersion("MASS"))
    writeLines("MASS@0.0.1", out)
    fav.import(out, "old")
    stopifnot(fails(AutoLibR:::stage_fav("old", NULL, TRUE, installer = copy_pkg)),
              fav.versions("old")[["MASS"]] == "0.0.1")
  }
})
