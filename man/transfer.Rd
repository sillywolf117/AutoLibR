\name{fav.save}
\alias{fav.save}
\alias{fav.export}
\alias{fav.import}
\title{Capture and Transfer Package Favorites}
\description{Save attached packages or exchange a favorite as a text file.}
\usage{
fav.save(id, exclude = character(), overwrite = FALSE)
fav.export(id, file = basename(fav.path(id)), overwrite = FALSE)
fav.import(file, id = NULL, overwrite = FALSE)
}
\arguments{
\item{id}{Name or number as in \code{\link{fav.set}}. Import defaults to
the exported ID or the ID in a local favorite filename.}
\item{exclude}{Additional package names to omit.}
\item{overwrite}{Set TRUE to replace an existing destination.}
\item{file}{Local file path. Export defaults to the working directory.}
}
\details{
Save captures attached packages in reverse search order, excluding base
priority packages and AutoLibR. Direct versions are recorded when available. Namespace-only dependencies are omitted. Export writes a header with an encoded ID followed by
one package name per line. For a plain list, supply an ID when importing.
Import does not install or attach packages. Inspect names before loading
with \code{\link{fav.library}}.
}
\value{The destination file path, invisibly.}
\examples{
local({
  old <- options(AutoLibR.fav.dir = tempfile())
  on.exit(options(old))
  fav.save("analysis")
  path <- fav.export("analysis", tempfile())
  fav.import(path, "copy")
})
}
