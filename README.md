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

### Batch failures and optional pak

`autolib()` and `fav.library()` continue after individual failures and issue a final warning listing each failed package and reason. Check the result in automated scripts. `autolib()` invisibly returns successful names. Use `fav.library(01, logical.return = TRUE)` to check whether all succeeded.

```r
options(AutoLibR.pak = TRUE)  # optional, off by default
requested <- c("ggplot2", "ape")
loaded <- autolib(requested)
setdiff(requested, loaded)
```

An installed pak can handle each missing package and its dependencies. Otherwise R uses install.packages. Confirmation, repository settings and retries still apply. Diagnostics retain installer messages and suggest checks for failed downloads, permissions, locks, disk space, dependencies, build tools and R compatibility. Only a complete negative search of configured and Bioconductor source indexes suggests checking spelling or GitHub. GitHub packages are never installed automatically by this hint.

## Package favorites

```r
library(AutoLibR)
fav.set(01, c("ggplot2", "ape", "vegan"))
fav.library(01)
fav.add(01, "dplyr")
fav.remove(01, "ape")
fav.list()
fav.path(01)
# fav.delete(01)
```

Each favorite is a local plain-text file (one package per line, e.g.
`fav-01.txt`) in the directory returned by
`tools::R_user_dir("AutoLibR", "config")`. Use
`options(AutoLibR.fav.dir = "path/to/favorites")` to select another directory.
Files are created when a favorite is saved and persist across R sessions.
Use a name or a positive whole-number ID; R treats `01` and `1` as the
same number. Quoted IDs such as `fav.library("01")` work too.
`fav.library()` uses the existing AutoLibR installation policy and accepts
ordinary loading options (e.g. `quietly = TRUE`, `lib.loc`, `logical.return`).
The existing `library()` wrapper is unchanged. R 4.0.0 or newer is required.
Only load favorites and repositories you trust.

## Save and share favorites

Capture attached packages at the end of an analysis. Export a copy to the working directory.

```r
library(AutoLibR)
fav.save("生态学", exclude = "devtools")
fav.export("生态学", "ecology.txt")
```

On another computer, import the list and review it before loading.

```r
library(AutoLibR)
fav.import(file.choose())
fav.list()[["生态学"]]
options(AutoLibR.confirm = TRUE)
fav.library("生态学")
```

`fav.save()` excludes base packages, AutoLibR and namespace-only dependencies. Files include available direct versions. Names allow up to 96 UTF-8 bytes. Digit-only names are numeric IDs. Use `fav.path()` to find the encoded filename. All three new functions refuse overwrites unless `overwrite = TRUE`. Import with `id = "copy"` to rename. Import alone never installs or attaches packages.

## Versions and private libraries

New favorites pin installed direct packages. Old lists and missing packages remain unpinned. Exports include pins. After importing, choose restore or update.

```r
install.packages(c("pak", "callr"))
library(AutoLibR)
fav.versions("analysis")
fav.sysreqs("analysis")
fav.restore("analysis")  # request saved versions
# OR update with an optional project check
fav.update("analysis", test = function() isTRUE(1 + 1 == 2))
```

Updates resolve current repository versions and can downgrade packages. Restore requires available sources. Both stage a private library and verify attachment in a fresh R process with sf projection and igraph graph checks when relevant. Supply a self-contained function returning TRUE for your analysis. Only success switches the manifest. Restart R before loading. Old libraries remain on disk. Transitive dependencies, R and OS versions are not pinned. System reports depend on platform. Install OS prerequisites separately.
