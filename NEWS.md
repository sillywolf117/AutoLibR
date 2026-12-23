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
