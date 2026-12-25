fav.sysreqs <- function(id) {
  pkgs <- setdiff(fav_read(id), base_names())
  if (!length(pkgs)) return(invisible(NULL))
  if (!requireNamespace("pak", quietly = TRUE))
    stop("Install pak to inspect system requirements.")
  pak::pkg_sysreqs(pkgs)
}

stage_install <- function(pkgs, dir) {
  if (!length(pkgs)) return(invisible(NULL))
  if (!requireNamespace("pak", quietly = TRUE))
    stop("Install pak for isolated updates and restores.")
  if (isTRUE(getOption("AutoLibR.confirm", FALSE)) &&
      (!interactive() || tolower(trimws(readline("Install into a new library? [y/N] "))) != "y"))
    stop("Installation not confirmed.")
  repos <- getOption("AutoLibR.repos", getOption("repos"))
  if (!length(repos)) repos <- c(CRAN = "https://cloud.r-project.org")
  repos[repos == "@CRAN@"] <- "https://cloud.r-project.org"
  old <- options(repos = repos, pkg.sysreqs = FALSE,
                 pkg.use_bioconductor = isTRUE(getOption("AutoLibR.bioc", TRUE)))
  on.exit(options(old))
  pak::pkg_install(pkgs, lib = dir, ask = FALSE, upgrade = FALSE)
}

# Serialized by callr. Keep this function independent of the parent namespace.
verify_stage <- function(pkgs, direct, dir, test) {
  .libPaths(c(dir, .Library))
  versions <- character(length(pkgs))
  names(versions) <- pkgs
  for (p in pkgs) {
    if (p %in% direct && !length(find.package(p, lib.loc = dir, quiet = TRUE)))
      stop("Missing staged package: ", p)
    base::library(p, character.only = TRUE, lib.loc = .libPaths())
    if (p %in% direct) {
      actual <- getNamespaceInfo(asNamespace(p), "path")
      if (normalizePath(dirname(actual)) != normalizePath(dir))
        stop("Loaded outside staging library: ", p)
      versions[p] <- as.character(getNamespaceVersion(p))
    }
  }
  if ("sf" %in% pkgs) {
    point <- getExportedValue("sf", "st_sfc")(getExportedValue("sf", "st_point")(c(1, 1)), crs = 4326)
    stopifnot(all(is.finite(getExportedValue("sf", "st_coordinates")(getExportedValue("sf", "st_transform")(point, 3857)))))
  }
  if ("igraph" %in% pkgs)
    stopifnot(getExportedValue("igraph", "vcount")(getExportedValue("igraph", "make_ring")(3)) == 3)
  if (!is.null(test) && !isTRUE(test())) stop("Custom check must return TRUE.")
  versions
}

stage_fav <- function(id, test, restore, installer = stage_install) {
  if (!is.null(test) && !is.function(test)) stop("Supply a test function.")
  if (!requireNamespace("callr", quietly = TRUE)) stop("Install callr for validation.")
  file <- fav.path(id)
  original <- readLines(file, warn = FALSE)
  m <- parse_fav(original, TRUE)
  direct <- setdiff(m$packages, base_names())
  if (!length(m$packages)) stop("Empty favorite.")
  refs <- if (restore) entries(m$versions[direct]) else direct
  root <- file.path(fav_dir(), "libraries")
  if (!dir.exists(root)) dir.create(root, recursive = TRUE)
  dir <- tempfile("lib-", tmpdir = root)
  if (!dir.create(dir)) stop("Cannot create staging library.")
  committed <- FALSE
  on.exit(if (!committed) unlink(dir, recursive = TRUE), add = TRUE)
  dir <- normalizePath(dir)
  v <- tryCatch({
    installer(refs, dir)
    callr::r(verify_stage, args = list(m$packages, direct, dir, test),
             libpath = c(dir, .Library), user_profile = FALSE,
             system_profile = FALSE)
  }, error = function(e) {
    stop(conditionMessage(e), "\nFavorite unchanged. Check fav.sysreqs() for system dependencies.",
         call. = FALSE)
  })
  pinned <- direct[nzchar(m$versions[direct])]
  if (restore && length(pinned) && any(package_version(v[pinned]) != package_version(m$versions[pinned])))
    stop("Exact version unavailable. Favorite unchanged.")
  if (!identical(readLines(file, warn = FALSE), original))
    stop("Favorite changed during validation. Retry.")
  fav_write(file, c(paste("# library", basename(dir)), entries(v)))
  committed <- TRUE
  invisible(v)
}

fav.update <- function(id, test = NULL) stage_fav(id, test, FALSE)
fav.restore <- function(id, test = NULL) stage_fav(id, test, TRUE)
