# Rubs the words out of every logo in the bank: reads assets/logos/<logo>.svg,
# deletes the elements each question lists under `blank:` and writes
# <logo>-blank.svg. Rscript R/logos.R
source("R/quiz.R")
library(xml2)

# `blank:` entries are XPath written without namespaces, e.g. "(//path)[3]".
unprefix <- function(x) gsub("//([A-Za-z]+)", "//*[local-name()='\\1']", x)

for (r in read_rounds(used_only = FALSE)) for (q in r$questions) {
  if (is.null(q$logo)) next
  svg <- read_xml(logo_path(q, blank = FALSE))
  for (x in q$blank) {
    hits <- xml_find_all(svg, unprefix(x))
    if (length(hits) == 0) stop(q$id, ": nothing matches ", x, call. = FALSE)
    xml_remove(hits)
  }
  write_xml(svg, logo_path(q))
  message("blanked ", q$logo)
}
