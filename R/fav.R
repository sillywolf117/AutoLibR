# Only numbered favorites are accepted, to avoid masking real package names.
fav_id <- function(id) {
  if (is.character(id) && length(id) == 1L && !is.na(id) &&
      grepl("^[0-9]+$", id)) {
    id <- suppressWarnings(as.numeric(id))
  }
  if (!is.numeric(id) || length(id) != 1L || !is.finite(id) ||
      id < 1 || id > .Machine$integer.max || id != floor(id))
    stop("Favorite ID must be a positive integer.", call. = FALSE)
  sprintf("%02d", as.integer(id))
}

fav_dir <- function() {
  path <- getOption("AutoLibR.fav.dir")
  if (is.null(path)) path <- tools::R_user_dir("AutoLibR", "config")
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !nzchar(path))
    stop("AutoLibR.fav.dir must be a directory path.", call. = FALSE)
  path.expand(path)
}

fav.path <- function(id) {
  file.path(fav_dir(), paste0("fav-", fav_id(id), ".txt"))
}

fav_packages <- function(packages) {
  if (!is.character(packages) || anyNA(packages) ||
      any(!grepl("^[A-Za-z]([A-Za-z0-9.]*[A-Za-z0-9])?$", packages)))
    stop("Supply a character vector of valid package names.", call. = FALSE)
  unique(unname(packages))
}

fav_read <- function(id) {
  path <- fav.path(id)
  if (!file.exists(path))
    stop("Favorite ", fav_id(id), " does not exist. Use fav.set() to create it.",
         call. = FALSE)
  fav_packages(readLines(path, warn = FALSE, encoding = "UTF-8"))
}

fav.set <- function(id, packages) {
  path <- fav.path(id)
  packages <- fav_packages(packages)
  dir <- dirname(path)
  if (!dir.exists(dir) && !dir.create(dir, recursive = TRUE) && !dir.exists(dir))
    stop("Cannot create favorite directory: ", dir, call. = FALSE)
  tmp <- tempfile(".fav-", tmpdir = dir)
  on.exit(unlink(tmp), add = TRUE)
  writeLines(packages, tmp, useBytes = TRUE)
  if (!file.rename(tmp, path))
    stop("Cannot save favorite: ", path, call. = FALSE)
  invisible(path)
}

fav.list <- function() {
  files <- list.files(fav_dir(), pattern = "^fav-[0-9]+\\.txt$")
  ids <- sub("^fav-([0-9]+)\\.txt$", "\\1", files)
  # Ignore manually added filenames that don't follow the canonical format.
  ids <- ids[vapply(ids, function(id) {
    tryCatch(identical(fav_id(id), id), error = function(e) FALSE)
  }, logical(1))]
  ids <- ids[order(as.numeric(ids))]
  result <- lapply(ids, fav_read)
  names(result) <- ids
  result
}

fav.add <- function(id, packages) {
  fav.set(id, c(fav_read(id), fav_packages(packages)))
}

fav.remove <- function(id, packages) {
  fav.set(id, setdiff(fav_read(id), fav_packages(packages)))
}

fav.delete <- function(id) {
  path <- fav.path(id)
  if (!file.exists(path))
    stop("Favorite ", fav_id(id), " does not exist.", call. = FALSE)
  if (!file.remove(path))
    stop("Cannot delete favorite: ", path, call. = FALSE)
  invisible(TRUE)
}

fav.library <- function(id, ..., logical.return = FALSE) {
  dots <- match.call(expand.dots = FALSE)$...
  allowed <- setdiff(names(formals(base::library)),
                     c("package", "help", "character.only", "logical.return"))
  if (length(dots) && (is.null(names(dots)) || any(!names(dots) %in% allowed)))
    stop("Supply only named package-loading options to fav.library().", call. = FALSE)
  packages <- tryCatch(fav_read(id), error = function(e) {
    if (isTRUE(logical.return)) return(NULL)
    stop(e)
  })
  if (is.null(packages)) return(invisible(FALSE))
  result <- if (isTRUE(logical.return)) TRUE else NULL
  for (p in packages) {
    result <- library(p, ..., character.only = TRUE,
                      logical.return = logical.return)
    if (isTRUE(logical.return) && !isTRUE(result)) return(invisible(FALSE))
  }
  invisible(result)
}
