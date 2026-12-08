#' Write a small example corpus (openalexPro ecosystem standard, P7)
#'
#' Builds a corpus from the stored records of seven deposits of the IPBES Zenodo
#' community shipped with the package (`inst/extdata/example/`), offline and
#' through the same code as [zenodo_fetch()] uses (the internal `zenodo_build()`): the corpus
#' in `output/corpus/query=example/` and the link table in `output/links/query=example/`.
#' The deposits cite each other, have several versions, and link to DOIs,
#' a handle and an ISBN outside the corpus.
#'
#' Used by the package's tests and by the ecosystem's compliance checks.
#' @param output Project folder to write into.
#' @return The path of the corpus folder.
#' @export
#' @examples
#' corpus <- zenodo_example_corpus(tempfile())
#' list.files(corpus, recursive = TRUE)
zenodo_example_corpus <- function(output = tempfile()) {
  dir.create(file.path(output, "raw"), recursive = TRUE, showWarnings = FALSE)
  src <- system.file(
    "extdata",
    "example",
    "raw",
    "example",
    package = "openalexImportZenodo",
    mustWork = TRUE
  )
  file.copy(src, file.path(output, "raw"), recursive = TRUE)
  suppressMessages(zenodo_build(output, "example"))
  file.path(output, "corpus")
}
