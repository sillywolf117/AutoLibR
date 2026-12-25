# AutoLibR 0.6.0

- Pin available direct versions and preserve pins in exports.
- Add staged updates, exact direct restores and system dependency reports.

# AutoLibR 0.5.0

- Continue autolib() and fav.library() after individual failures and report all failures in a final warning. Check return values in scripts that previously relied on errors.
- Opt into installed pak with options(AutoLibR.pak = TRUE).
- Distinguish incomplete repository checks, missing packages and installation errors.

# AutoLibR 0.4.0

- Use names, including Chinese names, alongside existing numbered favorites.
- Capture attached packages with fav.save() and exchange text lists with
  fav.export() and fav.import(). These functions refuse overwrites by default.

# AutoLibR 0.3.0

- Add persistent numbered package favorites (`fav.set()`, `fav.list()`,
  `fav.add()`, `fav.remove()`, `fav.delete()`, `fav.path()` and `fav.library()`).
- Load favorites with `fav.library(01)` or `fav.library("01")`, without changing the existing `library()` wrapper.

# AutoLibR 0.2.0

- Load multiple packages with autolib().
- Add optional confirmation, logging, repository overrides and bounded retries.
- Support Bioconductor lookup through an existing BiocManager installation.

# AutoLibR 0.1.0

- Install missing packages when library() is called.
