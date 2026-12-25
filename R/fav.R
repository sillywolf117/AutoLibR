fav_id <- function(id) {
  if (is.character(id) && length(id) == 1L && !is.na(id) &&
      !grepl("^[0-9]+$", id)) {
    id <- enc2utf8(unname(id))
    if (!validUTF8(id) || !nzchar(trimws(id)) || nchar(id, "bytes") > 96L ||
        id %in% c(".", "..") || any(as.integer(charToRaw(id)) %in% c(0:31, 47, 92, 127)))
      stop("Invalid favorite name. Use 1-96 UTF-8 bytes without path separators.")
    return(id)
  }
  if (is.character(id) && length(id) == 1L && !is.na(id)) {
    id <- suppressWarnings(as.numeric(id))
  }
  if (!is.numeric(id) || length(id) != 1L || !is.finite(id) ||
      id < 1 || id > .Machine$integer.max || id != floor(id))
    stop("Favorite ID must be a positive integer or a name.", call. = FALSE)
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

# Encode names so case-insensitive filesystems preserve distinct IDs.
fav_key <- function(id) {
  id <- fav_id(id)
  if (grepl("^[0-9]+$", id)) return(id)
  paste0("n", paste(as.character(charToRaw(id)), collapse = ""))
}

fav_decode <- function(key) {
  id <- key
  if (startsWith(key, "n")) {
    if (!grepl("^n([a-f0-9]{2}){1,96}$", key)) stop("Invalid favorite key.")
    pos <- seq.int(2L, nchar(key), 2L)
    bytes <- strtoi(substring(key, pos, pos + 1L), base = 16L)
    if (any(bytes == 0L)) stop("Invalid favorite key.")
    id <- rawToChar(as.raw(bytes))
    Encoding(id) <- "UTF-8"
    if (!validUTF8(id)) stop("Invalid UTF-8 favorite name.")
  }
  if (!identical(fav_key(id), key)) stop("Invalid favorite key.")
  id
}

fav.path <- function(id) {
  file.path(fav_dir(), paste0("fav-", fav_key(id), ".txt"))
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
  manifest(id)$packages
}

fav.set <- function(id, packages) {
  path <- fav.path(id)
  packages <- fav_packages(packages)
  fav_write(path, entries(capture_versions(packages)))
}

fav_write <- function(path, packages) {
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
  files <- list.files(fav_dir(), pattern = "^fav-([0-9]+|n[0-9a-f]+)\\.txt$")
  keys <- sub("^fav-(.*)\\.txt$", "\\1", files)
  ids <- vapply(keys, function(key) {
    tryCatch(fav_decode(key), error = function(e) NA_character_)
  }, character(1), USE.NAMES = FALSE)
  ids <- ids[!is.na(ids)]
  numeric_id <- grepl("^[0-9]+$", ids)
  numbers <- ids[numeric_id]
  ids <- c(numbers[order(as.numeric(numbers))], sort(ids[!numeric_id]))
  result <- lapply(ids, fav_read)
  names(result) <- ids
  result
}

fav.add <- function(id, packages) {
  edit_fav(id, unique(c(fav_read(id), fav_packages(packages))))
}

fav.remove <- function(id, packages) {
  edit_fav(id, setdiff(fav_read(id), fav_packages(packages)))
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
  m <- tryCatch(manifest(id), error = function(e) {
    if (isTRUE(logical.return)) return(NULL)
    stop(e)
  })
  if (is.null(m)) return(invisible(FALSE))
  args <- list(...)
  if (!is.null(m$key)) {
    dir <- private_dir(m$key)
    if (!dir.exists(dir)) stop("Private library missing. Run fav.restore().")
    old <- .libPaths()
    on.exit(.libPaths(old))
    .libPaths(c(dir, old))
    args$lib.loc <- unique(c(dir, args$lib.loc, old))
  }
  batch_load(m$packages, function(p) {
    check_pin(p, m$versions[[p]], args$lib.loc)
    do.call(library, c(list(package = p, character.only = TRUE), args))
  }, favorite = TRUE, logical.return = logical.return)
}
