install_missing <- function(pkg, loc) {
  if (isTRUE(getOption("AutoLibR.confirm", FALSE)) &&
      (!interactive() || !identical(tolower(trimws(
        readline(paste0("Install ", pkg, "? [y/N] ")))), "y"))) return(FALSE)
  repos <- getOption("AutoLibR.repos", getOption("repos"))
  if (!length(repos)) repos <- c(CRAN = "https://cloud.r-project.org")
  repos[repos == "@CRAN@"] <- "https://cloud.r-project.org"
  args <- list(pkgs = pkg, repos = repos)
  if (length(loc)) args$lib <- loc[1L]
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
  for (i in seq_len(1L + retries)) {
    note(paste("\u6b63\u5728\u5b89\u88c5", pkg, i))
    tryCatch({
      if (isTRUE(getOption("AutoLibR.bioc", TRUE)) &&
          requireNamespace("BiocManager", quietly = TRUE) &&
          !pkg %in% rownames(utils::available.packages(repos = repos))) {
        br <- BiocManager::repositories()
        bio <- br[startsWith(names(br), "BioC")]
        if (length(bio) && pkg %in% rownames(utils::available.packages(repos = bio)))
          args$repos <- c(repos, bio)
      }
      do.call(utils::install.packages, args)
    }, error = function(e) note(conditionMessage(e)))
    if (length(find.package(pkg, lib.loc = loc, quiet = TRUE))) {
      note(paste("\u5df2\u5b89\u88c5", pkg))
      return(TRUE)
    }
    if (i <= retries) Sys.sleep(i)
  }
  note(paste("\u5b89\u88c5\u5931\u8d25", pkg))
  FALSE
}
