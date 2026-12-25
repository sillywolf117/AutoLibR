# One manifest per favorite. Never accept a library path from an export.
base_names <- function() rownames(utils::installed.packages(
  lib.loc = .Library, priority = "base"))

current_version <- function(p) {
  if (p %in% loadedNamespaces()) return(as.character(getNamespaceVersion(p)))
  if (!length(find.package(p, quiet = TRUE))) return("")
  utils::packageDescription(p, fields = "Version")
}

capture_versions <- function(pkgs) {
  v <- vapply(pkgs, current_version, character(1))
  names(v) <- pkgs
  v[pkgs %in% base_names()] <- ""
  v
}

parse_fav <- function(lines, local = FALSE) {
  key <- NULL
  if (local && length(lines) && startsWith(lines[1L], "# library ")) {
    key <- substring(lines[1L], 11L)
    if (!grepl("^lib-[0-9a-f]+$", key)) stop("Invalid library identifier.")
    lines <- lines[-1L]
  }
  if (any(!grepl("^[A-Za-z][A-Za-z0-9.]*(@[0-9]+([.-][0-9]+)+)?$", lines)))
    stop("Invalid favorite entry.")
  pkgs <- fav_packages(sub("@.*$", "", lines))
  if (length(pkgs) != length(lines)) stop("Duplicate favorite entry.")
  versions <- sub("^[^@]+@?", "", lines)
  names(versions) <- pkgs
  list(packages = pkgs, versions = versions, key = key)
}

manifest <- function(id) parse_fav(readLines(fav.path(id), warn = FALSE,
                                             encoding = "UTF-8"), TRUE)

entries <- function(v) {
  if (!length(v)) return(character())
  ifelse(nzchar(v), paste0(names(v), "@", v), names(v))
}

fav.versions <- function(id) manifest(id)$versions

private_dir <- function(key) file.path(fav_dir(), "libraries", key)

# Keep existing pins and the private library when editing membership.
edit_fav <- function(id, packages) {
  m <- manifest(id)
  v <- capture_versions(packages)
  keep <- intersect(packages, m$packages)
  v[keep] <- m$versions[keep]
  fav_write(fav.path(id), c(if (!is.null(m$key)) paste("# library", m$key), entries(v)))
}

check_pin <- function(p, version, lib) {
  if (!nzchar(version)) return(invisible(NULL))
  path <- find.package(p, lib.loc = lib, quiet = TRUE)
  if (!length(path) || utils::packageVersion(p, lib.loc = dirname(path[1L])) != package_version(version))
    stop("Requires ", p, " ", version, ". Run fav.restore() or fav.update().")
  if (p %in% loadedNamespaces() && package_version(current_version(p)) != package_version(version))
    stop("Different version already loaded. Restart R before loading this favorite.")
}
