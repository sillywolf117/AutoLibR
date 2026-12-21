library(AutoLibR)
options(AutoLibR.confirm = TRUE, AutoLibR.bioc = FALSE)
stopifnot(library(stats, logical.return = TRUE))
p <- "utils"
stopifnot(library(p, character.only = TRUE, logical.return = TRUE))
stopifnot(identical(autolib(c("stats","utils","stats")), c("stats","utils")))
absent_name <- "AutoLibRAbsentTest"
bad_name <- "../bad"
stopifnot(!library(absent_name, character.only = TRUE, logical.return = TRUE))
stopifnot(inherits(try(library(bad_name, character.only = TRUE), silent = TRUE), "try-error"))
