\name{fav.set}
\alias{fav.set}
\alias{fav.list}
\alias{fav.add}
\alias{fav.remove}
\alias{fav.delete}
\alias{fav.path}
\alias{fav.library}
\title{Manage Named and Numbered Package Favorites}
\usage{
fav.set(id, packages)
fav.list()
fav.add(id, packages)
fav.remove(id, packages)
fav.delete(id)
fav.path(id)
fav.library(id, ..., logical.return = FALSE)
}
\arguments{
\item{id}{Positive whole-number ID or a character string of digits.
Leading zeroes are ignored. Alternatively supply a nonblank name of up to 96 UTF-8 bytes without path separators or control characters.}
\item{packages}{Character vector of trusted package names.}
\item{...}{Other named package-loading arguments (such as \code{quietly} and \code{lib.loc}). Do not supply \code{character.only} or \code{help}.}
\item{logical.return}{If TRUE, return FALSE for a missing favorite or a failed load reported by the library wrapper.}
}
\description{
Save groups of package names in local plain-text files, with one name per
line. Use \code{fav.library(01)} to load a favorite in order.
}
\details{
Files are stored in \code{tools::R_user_dir("AutoLibR", "config")} by default.
Set the \code{AutoLibR.fav.dir} option to use another directory.
\code{fav.set} creates or replaces a favorite; \code{fav.add} and
\code{fav.remove} modify an existing favorite. Duplicate names are removed.
Empty favorites are allowed and loading one is a no-op.
Only use trusted favorites and repositories.
}
\value{
\code{fav.list} returns a named list of package vectors.
\code{fav.path} returns a file path.
\code{fav.set}, \code{fav.add}, and \code{fav.remove} invisibly return the
saved path. \code{fav.delete} invisibly returns TRUE on success.
\code{fav.library} continues after individual failures, warns with a summary and returns FALSE invisibly if any fail. Otherwise it invisibly returns the last load result
(or NULL for an empty favorite). With \code{logical.return = TRUE}, it
returns TRUE on success (including empty favorites), and FALSE on failure
reported by the library wrapper or a missing or unreadable favorite.
}
\examples{
local({
  old <- options(AutoLibR.fav.dir = tempfile("favorites-"))
  on.exit(options(old), add = TRUE)
  fav.set(01, c("stats", "utils"))
  fav.list()
  fav.path(01)
  fav.library(01)
  fav.delete(01)
})
}
