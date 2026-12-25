install_missing <- function(pkg, loc) {
  if (isTRUE(getOption("AutoLibR.confirm", FALSE)) &&
      (!interactive() || !identical(tolower(trimws(
        readline(paste0("Install ", pkg, "? [y/N] ")))), "y"))) return("Installation declined or confirmation unavailable in non-interactive R.")
  repos <- getOption("AutoLibR.repos", getOption("repos"))
  if (!length(repos)) repos <- c(CRAN = "https://cloud.r-project.org")
  repos[repos == "@CRAN@"] <- "https://cloud.r-project.org"
  retries <- getOption("AutoLibR.retries", 1L)
  if (!is.numeric(retries) || length(retries) != 1L || !is.finite(retries) ||
      retries < 0 || retries > 3 || retries != floor(retries))
    stop("AutoLibR.retries must be 0, 1, 2 or 3.")
  logpath <- getOption("AutoLibR.log")
  note <- function(s) {
    message(s)
    if (!is.null(logpath)) tryCatch(
      cat(format(Sys.time()), s, "\n", file = logpath, append = TRUE),
      error = function(e) warning(conditionMessage(e)))
  }
  use_pak <- isTRUE(getOption("AutoLibR.pak", FALSE)) &&
    requireNamespace("pak", quietly = TRUE)
  for (i in seq_len(1L + retries)) {
    note(paste("\u6b63\u5728\u5b89\u88c5", pkg, i))
    issues <- character()
    record <- function(e) issues <<- c(issues, conditionMessage(e))
    withCallingHandlers(tryCatch({
      plan <- tryCatch(repo_plan(pkg, repos), error = function(e) {
        record(e)
        list(repos = repos, partial = TRUE)
      })
      install_one(pkg, loc, plan$repos, use_pak)
    }, error = record), warning = function(w) {
      record(w)
      invokeRestart("muffleWarning")
    })
    if (length(find.package(pkg, lib.loc = loc, quiet = TRUE))) {
      note(paste("\u5df2\u5b89\u88c5", pkg))
      if (length(issues)) warning(paste(unique(issues), collapse = "\n"), call. = FALSE)
      return(TRUE)
    }
    reason <- install_reason(issues, plan)
    if (i <= retries) note(paste(pkg, reason))
    if (i <= retries) Sys.sleep(i)
  }
  note(paste("\u5b89\u88c5\u5931\u8d25", pkg, reason))
  reason
}

install_one <- function(pkg, loc, repos, use_pak, backend = pak::pkg_install) {
  if (use_pak) {
    old <- options(repos = repos, pkg.use_bioconductor = FALSE, pkg.sysreqs = FALSE)
    on.exit(options(old))
    backend(pkg, lib = if (length(loc)) loc[1L] else NULL,
            ask = FALSE, upgrade = FALSE)
  } else if (length(loc)) {
    utils::install.packages(pkg, repos = repos, lib = loc[1L])
  } else {
    utils::install.packages(pkg, repos = repos)
  }
}

repo_plan <- function(pkg, repos, lookup = utils::available.packages,
                      bioc = bioc_sources) {
  # Inspect source indexes, including entries filtered out for this R.
  incomplete <- FALSE
  check <- function(urls) {
    db <- withCallingHandlers(
      lookup(repos = urls, type = "source", filters = list()),
      warning = function(w) incomplete <<- TRUE)
    if (!nrow(db)) incomplete <<- TRUE
    pkg %in% rownames(db)
  }
  if (check(repos)) return(list(repos = repos))
  bio <- bioc()
  if (length(bio) && check(bio)) return(list(repos = c(repos, bio)))
  # Still let the installer try binary-only and partially reachable mirrors.
  if (incomplete) return(list(repos = repos, partial = TRUE))
  if (!length(bio)) return(list(repos = repos, skipped = TRUE))
  list(repos = repos, missing = TRUE)
}

bioc_sources <- function() {
  if (!isTRUE(getOption("AutoLibR.bioc", TRUE)) ||
      !requireNamespace("BiocManager", quietly = TRUE)) return(NULL)
  br <- BiocManager::repositories()
  br[startsWith(names(br), "BioC")]
}

install_reason <- function(issues, plan = list()) {
  msg <- paste(unique(issues), collapse = " | ")
  has <- function(pattern) grepl(pattern, msg, ignore.case = TRUE)
  hint <- if (has("00LOCK|failed to lock")) "Library locked" else
    if (has("permission denied|not writable|access is denied")) "No write permission" else
    if (has("no space left|disk full")) "Insufficient disk space" else
    if (has("timeout|timed out|cannot open URL|unable to access index|download failed|SSL|resolve host")) "Network or repository unavailable" else
    if (has("Rtools|compilation failed|compiler|configuration failed|configure: error")) "Build tools or system libraries" else
    if (has("dependenc|dependency")) "Dependency failure" else
    if (has("requires R|version of R|R version")) "Check R version and platform compatibility" else
    "Installation failed"
  detail <- if (nzchar(msg)) paste0(hint, ": ", msg) else
    "Installation failed without details. Check the installer output."
  if (isTRUE(plan$missing))
    return(paste("Not listed in configured repositories or Bioconductor.",
                 "Check spelling and capitalization, or check whether the package is hosted on GitHub.",
                 detail))
  if (isTRUE(plan$partial))
    return(paste("Repository lookup incomplete. Check network and mirror settings.", detail))
  if (isTRUE(plan$skipped))
    return(paste("Not listed in configured sources. Bioconductor was not checked",
                 "(disabled or BiocManager unavailable).", detail))
  detail
}
