# Album-cover grids for "name the missing album": reads each question's `albums:`
# (iTunes collection ids in release order), fetches the 600px artwork and writes
# assets/albums/<id>.png, in rows of up to six with the year under each cover. Prints the
# `cover:` box that hides the 2011 album until the answer slide. Rscript R/albums.R
source("R/quiz.R")
library(magick)

size <- 300 # px per cover
cap <- 64 # room for the year underneath
gap <- 28

art <- function(id) {
  x <- jsonlite::fromJSON(sprintf("https://itunes.apple.com/lookup?id=%s&country=gb", id))$results
  if (!length(x)) stop("iTunes has no album ", id, call. = FALSE)
  image_scale(image_read(sub("100x100bb", "600x600bb", x$artworkUrl100)), sprintf("%dx%d!", size, size))
}

dir.create("assets/albums", showWarnings = FALSE)
for (r in read_rounds(used_only = FALSE)) for (q in r$questions) {
  if (is.null(q$albums)) next
  n <- length(q$albums)
  rows <- max(2, ceiling(n / 6))
  cols <- ceiling(n / rows)
  w <- cols * size + (cols - 1) * gap
  h <- rows * (size + cap) + (rows - 1) * gap
  img <- image_blank(w, h, "none")
  for (i in seq_len(n)) {
    a <- q$albums[[i]]
    row <- (i - 1) %/% cols
    in_row <- min(cols, n - row * cols)
    # A shorter last row is centred.
    x <- (w - (in_row * size + (in_row - 1) * gap)) / 2 + ((i - 1) %% cols) * (size + gap)
    y <- row * (size + cap + gap)
    img <- image_composite(img, art(a$itunes), operator = "over", offset = sprintf("+%d+%d", x, y))
    img <- image_annotate(img, a$year, size = 44, color = "#FFF4E0", gravity = "north",
      location = sprintf("%+d%+d", round(x + size / 2 - w / 2), y + size + 8))
    if (a$year == 2011) {
      message(q$id, " cover: [[", paste(round(100 * c(x / w, y / h, size / w, size / h), 1), collapse = ", "), "]]")
    }
  }
  image_write(img, sprintf("assets/albums/%s.png", q$id))
  message("drew ", q$id)
}
