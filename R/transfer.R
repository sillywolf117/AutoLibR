fav.save <- function(id, exclude = character(), overwrite = FALSE) {
  base_packages <- rownames(utils::installed.packages(
    lib.loc = .Library, priority = "base"))
  packages <- setdiff(rev(.packages()),
                      c(base_packages, "AutoLibR", fav_packages(exclude)))
  fav_store(id, packages, overwrite)
}

fav_destination <- function(path, overwrite) {
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !nzchar(path) || dir.exists(path))
    stop("Supply a file path.")
  if (file.exists(path) && !isTRUE(overwrite))
    stop("Destination exists. Use overwrite = TRUE to replace it.")
}

fav_store <- function(id, packages, overwrite) {
  fav_destination(fav.path(id), overwrite)
  fav.set(id, packages)
}

fav.export <- function(id, file = basename(fav.path(id)), overwrite = FALSE) {
  packages <- entries(fav.versions(id))
  fav_destination(file, overwrite)
  if (dir.exists(dirname(file)) &&
      identical(normalizePath(dirname(file)), normalizePath(fav_dir())))
    stop("Choose a destination outside the favorite store.")
  fav_write(file, c(paste0("# AutoLibR 2 ", fav_key(id)), packages))
}

fav.import <- function(file, id = NULL, overwrite = FALSE) {
  if (!is.character(file) || length(file) != 1L || is.na(file) ||
      !file.exists(file) || dir.exists(file)) stop("Supply a local file.")
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  prefix <- if (length(lines) && startsWith(lines[1L], "# AutoLibR 2 "))
    "# AutoLibR 2 " else "# AutoLibR 1 "
  if (length(lines) && startsWith(lines[1L], prefix)) {
    saved <- fav_decode(substring(lines[1L], nchar(prefix) + 1L))
    if (is.null(id)) id <- saved
    lines <- lines[-1L]
  } else if (is.null(id)) {
    key <- basename(file)
    if (!grepl("^fav-([0-9]+|n[0-9a-f]+)\\.txt$", key))
      stop("Supply id for a plain package list.")
    id <- fav_decode(sub("^fav-(.*)\\.txt$", "\\1", key))
  }
  v <- parse_fav(lines)$versions
  fav_destination(fav.path(id), overwrite)
  fav_write(fav.path(id), entries(v))
}
