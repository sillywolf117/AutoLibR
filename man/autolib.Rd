\name{autolib}
\alias{autolib}
\title{Attach Multiple Packages}
\usage{autolib(packages)}
\arguments{\item{packages}{Character vector of trusted package names.}}
\description{Calls the AutoLibR library wrapper for each distinct name in order.
Continues on individual failures and reports them in a final warning.
Set AutoLibR.pak to TRUE to use an installed pak backend (otherwise
install.packages is used). Set AutoLibR.confirm to TRUE to ask before installing.
AutoLibR.retries defaults to one retry. AutoLibR.log is an optional log path.
AutoLibR.repos overrides repos. AutoLibR.bioc enables fallback when BiocManager is installed.}
\value{Unique successfully attached package names, invisibly.}
\examples{autolib(c("stats", "utils"))}
