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
    reason <- tryCatch(install_missing(pkg, loc),
                       error = function(e) conditionMessage(e))
    if (!isTRUE(reason) || absent()) {
      if (isTRUE(eval(call[["logical.return"]], env))) return(invisible(FALSE))
      if (isTRUE(reason)) reason <- "Not found in the target library after installation."
      stop(errorCondition(paste0(pkg, ": ", reason), class = "autolibr_install"))
    }
  }
  eval(call, env)
}

autolib <- function(packages) {
  if (!is.character(packages)) stop("Supply a character vector.")
  batch_load(unique(packages), function(p) library(p, character.only = TRUE))
}

batch_load <- function(packages, load_one, favorite = FALSE, logical.return = FALSE) {
  failed <- character()
  loaded <- character()
  last <- NULL
  for (p in packages) {
    result <- tryCatch(load_one(p), error = identity)
    if (inherits(result, "error")) {
      stage <- if (inherits(result, "autolibr_install")) "Not installed" else "Not loaded"
      failed <- c(failed, paste0("[", stage, "] ", if (stage == "Not loaded")
        paste0(p, ": ") else "", conditionMessage(result)))
    } else {
      loaded <- c(loaded, p)
      last <- result
    }
  }
  if (length(failed))
    warning(paste(c(sprintf("AutoLibR: %d/%d failed", length(failed), length(packages)),
                    failed), collapse = "\n"), call. = FALSE)
  if (isTRUE(logical.return)) return(invisible(!length(failed)))
  if (favorite) return(invisible(if (length(failed)) FALSE else last))
  invisible(loaded)
}
