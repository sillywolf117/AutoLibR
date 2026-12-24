library(AutoLibR)
local({
  root <- tempfile()
  old <- options(AutoLibR.fav.dir = file.path(root, "first"),
                 AutoLibR.confirm = TRUE)
  on.exit({options(old); unlink(root, recursive = TRUE)}, add = TRUE)
  fails <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")
  name <- "\u751f\u6001\u5b66"
  fav.set(name, c("stats", "tools", "stats"))
  fav.set(01, "utils")
  fav.set("Plot", "stats")
  fav.set("plot", "utils")
  stopifnot(length(fav.list()) == 4L, fav.library(name, logical.return = TRUE),
            identical(fav.list()[[name]], c("stats", "tools")),
            fails(fav.set("../bad", "stats")), fails(fav.set(" ", "stats")))
  fav.add(name, "utils")
  fav.remove(name, "stats")
  out <- file.path(root, "shared.txt")
  fav.export(name, out)
  stopifnot(fails(fav.export(name, out)), fails(fav.import(out)),
            fails(fav.save(name)), fails(fav.export(name, fav.path(1), TRUE)))
  legacy <- fav.path(01)
  options(AutoLibR.fav.dir = file.path(root, "second"))
  fav.import(out)
  fav.import(legacy)
  stopifnot(identical(fav.list()[[name]], c("tools", "utils")),
            identical(fav.list()[["01"]], "utils"))
  fav.import(out, "copy")
  if (requireNamespace("MASS", quietly = TRUE)) base::library(MASS)
  fav.save("copy", overwrite = TRUE)
  saved <- fav.list()[["copy"]]
  stopifnot(!any(c("stats", "tools", "base", "AutoLibR") %in% saved))
  if ("package:MASS" %in% search()) stopifnot("MASS" %in% saved)
  fav.save("filtered", exclude = "MASS")
  stopifnot(!"MASS" %in% fav.list()[["filtered"]])
  writeLines(c("stats", "stop('bad')"), out)
  stopifnot(fails(fav.import(out, name, overwrite = TRUE)),
            identical(fav.list()[[name]], c("tools", "utils")))
  fav.delete(name)
  stopifnot(!file.exists(fav.path(name)))
})
