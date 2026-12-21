\name{library}
\alias{library}
\title{Install Missing Packages and Attach Them}
\usage{library(package, ...)}
\arguments{
\item{package}{A package name. Omit to list installed packages.}
\item{...}{Arguments for \code{base::library}, including \code{character.only}.}
}
\description{Prints the Chinese character for empty when a package is absent, installs from configured repositories, then attaches it. Use only with trusted scripts and repositories. Use base::library to bypass installation.}
\value{The result of \code{base::library}.}
\examples{
library(stats)
}
