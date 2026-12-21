# AutoLibR

[中文说明](README_CN.md) · SillyWolf117 · GPL-3

When a package is missing, AutoLibR prints “空”, tries to install it, and attaches it. Installed packages go straight to base R for loading.

## Install from GitHub

```r
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
remotes::install_github("sillywolf117/AutoLibR", upgrade = "never")
```

## Install and run

Download the source tarball and select it in the file picker.

```r
install.packages(file.choose(), repos = NULL, type = "source")
AutoLibR::autolib(c("ggplot2", "ape"))
```

To use the wrapper throughout the session, attach the package. This masks base R's library function. Use only trusted scripts, names and repositories, since installation can run code.

```r
library(AutoLibR)
options(AutoLibR.confirm = TRUE)
library(ggplot2)
base::library(stats) # bypass automatic installation
```

## Options

- AutoLibR.confirm defaults to FALSE. TRUE asks first and declines in noninteractive sessions.
- AutoLibR.retries defaults to 1. Choose 0 to 3 additional attempts.
- AutoLibR.log defaults to NULL. Supply a writable file path for an append-only status log.
- AutoLibR.repos defaults to the session repositories. The CRAN placeholder uses cloud.r-project.org.
- AutoLibR.bioc defaults to TRUE. When BiocManager is installed, missing names can also be searched in Bioconductor. Set FALSE to restrict requests to configured repositories.

Batch loading stops on the first error. Earlier changes remain in the session.
