\name{fav.update}
\alias{fav.update}
\alias{fav.versions}
\alias{fav.restore}
\alias{fav.sysreqs}
\title{Inspect, Restore and Validate Favorite Versions}
\usage{
fav.versions(id)
fav.update(id, test = NULL)
fav.restore(id, test = NULL)
fav.sysreqs(id)
}
\arguments{
\item{id}{Favorite name or number.}
\item{test}{Optional self-contained function of no arguments returning TRUE.
Runs in a fresh R process after attachment.}
}
\description{
Inspect direct package versions, query system requirements with pak, or
stage a new private library with pak and validate it with callr.
Update resolves current packages. Restore requests exact saved versions
where available. Base packages follow R. Unpinned entries use current versions.
A failure leaves the original manifest active. A successful switch keeps the
previous library on disk. Restart R before using a changed library.
}
\value{Named version strings (empty for unpinned entries), invisibly for
update and restore. The system query returns the pak report or NULL.}
