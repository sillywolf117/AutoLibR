library(AutoLibR)
local({
  dir <- tempfile("autolibr-favorites-")
  old <- options(AutoLibR.fav.dir = dir, AutoLibR.confirm = TRUE,
                 AutoLibR.bioc = FALSE)
  on.exit({options(old); unlink(dir, recursive = TRUE)}, add = TRUE)
  bad <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")
  stopifnot(length(fav.list()) == 0L)
  path <- fav.set(01, c("stats", "utils", "stats"))
  stopifnot(basename(path) == "fav-01.txt", file.exists(path),
            identical(readLines(path), c("stats", "utils")),
            identical(fav.path("001"), path),
            identical(fav.list()[["01"]], c("stats", "utils")),
            fav.library(01, logical.return = TRUE),
            fav.library("01", logical.return = TRUE, quietly = TRUE,
                        lib.loc = .Library),
            bad(fav.library(01, help = "stats")),
            bad(fav.library(01, "stats")))
  id <- "01"
  stopifnot(fav.library(id, logical.return = TRUE))
  fav.add(01, c("tools", "stats"))
  fav.remove(01, "utils")
  stopifnot(identical(readLines(path), c("stats", "tools")),
            fav.library(01, logical.return = TRUE), "package:tools" %in% search())
  fav.set(02, "utils")
  stopifnot(identical(names(fav.list()), c("01", "02")))
  stopifnot(bad(fav.set("../escape", "stats")),
            bad(fav.set(0, "stats")), bad(fav.set(1.5, "stats")),
            bad(fav.set(01, c("stats", "../escape"))),
            identical(readLines(path), c("stats", "tools")))
  fav.set(03, c("AutoLibRAbsentTest", "stats"))
  stopifnot(!fav.library(03, logical.return = TRUE),
            identical(suppressWarnings(fav.library(03)), FALSE),
            !fav.library(99, logical.return = TRUE),
            bad(fav.library(99)))
  fav.remove(02, "utils")
  stopifnot(length(fav.list()[["02"]]) == 0L,
            fav.library(02, logical.return = TRUE))
  fav.delete(01)
  stopifnot(!file.exists(path), bad(fav.delete(01)),
            AutoLibR::library(stats, logical.return = TRUE),
            bad(AutoLibR::library(01)))
})
