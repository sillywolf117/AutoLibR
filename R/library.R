library <- function(package, ...) {
  call <- match.call(definition = base::library)
  call[[1L]] <- quote(base::library)
  env <- parent.frame()
  if (missing(package) || "help" %in% names(call))
    return(eval(call, env))
  flag <- eval(call[["character.only"]], env)
  pkg <- if (isTRUE(flag)) package else as.character(substitute(package))
  if (!is.character(pkg) || length(pkg) != 1L || is.na(pkg) ||
      !grepl("^[A-Za-z]([A-Za-z0-9.]*[A-Za-z0-9])?$", pkg))
    stop("Invalid package name. Use character.only = TRUE for variables.")
  loc <- eval(call[["lib.loc"]], env)
  call$package <- pkg
  call$character.only <- TRUE
  call["lib.loc"] <- list(loc)
  absent <- function() !length(find.package(pkg, lib.loc = loc, quiet = TRUE))
  if (absent()) {
    message("\u7a7a")
    if (!install_missing(pkg, loc) || absent()) {
      if (isTRUE(eval(call[["logical.return"]], env))) return(invisible(FALSE))
      stop("Package unavailable: ", pkg, ". Check name, repositories and permissions.")
    }
  }
  eval(call, env)
}

autolib <- function(packages) {
  if (!is.character(packages)) stop("Supply a character vector.")
  for (p in unique(packages)) library(p, character.only = TRUE)
  invisible(unique(packages))
}
