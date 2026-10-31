# Copies the rendered deck to docs/ for GitHub Pages: docs/index.html, its quiz_files/
# and only the assets it uses. quarto render quiz.qmd && Rscript R/publish.R
html <- readLines("quiz.html", warn = FALSE, encoding = "UTF-8")
# Local paths only: a quote or bracket before them (not e.g. Apple's .../itunes-assets/...).
used <- unique(unlist(regmatches(html, gregexpr("(?<=[\"'(])assets/[^\"' )]+", html, perl = TRUE))))

unlink("docs", recursive = TRUE)
dir.create("docs")
writeLines(html, "docs/index.html", useBytes = TRUE)
invisible(file.copy("quiz_files", "docs", recursive = TRUE))
for (f in used) {
  dir.create(dirname(file.path("docs", f)), recursive = TRUE, showWarnings = FALSE)
  invisible(file.copy(f, file.path("docs", f)))
}
invisible(file.create("docs/.nojekyll")) # serve quiz_files/ as is, no Jekyll

missing <- used[!file.exists(file.path("docs", used))]
if (length(missing)) stop("not copied: ", paste(missing, collapse = ", "), call. = FALSE)
message("docs/: index.html + ", length(used), " assets")
