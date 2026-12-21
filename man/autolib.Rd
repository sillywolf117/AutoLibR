\name{autolib}
\alias{autolib}
\title{Attach Multiple Packages}
\usage{autolib(packages)}
\arguments{\item{packages}{Character vector of trusted package names.}}
\description{Calls the AutoLibR library wrapper for each distinct name in order.
Stops on failure. Set AutoLibR.confirm to TRUE to ask before installing.
AutoLibR.retries defaults to one retry. AutoLibR.log is an optional log path.
AutoLibR.repos overrides repos. AutoLibR.bioc enables fallback when BiocManager is installed.}
\value{Unique package names, invisibly.}
\examples{autolib(c("stats", "utils"))}
