# Writes assets/illustrations/rebus.yml from the picture tiles of the questions
# in use, then has bananarama draw any that don't exist yet. Rscript R/illustrate.R
source("R/quiz.R")

tiles <- list()
for (r in read_rounds()) for (q in r$questions) for (t in q$tiles) {
  if (!is.null(t$img)) tiles[[t$img]] <- list(name = t$img, description = t$prompt)
}

yaml::write_yaml(list(
  defaults = list(
    `aspect-ratio` = "1:1",
    n = 2L,
    style = paste(
      "Flat cut-paper Halloween illustration of a single centred subject on a plain cream (#FFF4E0) background.",
      "Bold simple shapes, thick outlines, friendly and slightly spooky, like a party invitation.",
      "Palette limited to pumpkin orange #FF6F08, aubergine #363039, purple #872FE0 and slime green #89E031,",
      "plus the subject's natural colour where it is needed to recognise it.",
      "The subject must be instantly recognisable from across a room.",
      "No text, no letters and no numbers anywhere in the image."
    )
  ),
  `output-dir` = "rebus",
  images = unname(tiles)
), "assets/illustrations/rebus.yml")

readRenviron(".env")
bananarama::bananarama("assets/illustrations/rebus.yml")
