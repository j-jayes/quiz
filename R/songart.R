# Album art for each song: Spotify's 640px cover of the track's own album, from its
# oEmbed, plus a heavily blurred copy for the question slide. Only fetches missing ones.
# Rscript R/songart.R
source("R/quiz.R")
library(magick)

dir.create("assets/music", showWarnings = FALSE)
for (r in read_rounds(used_only = FALSE)) for (q in r$questions) {
  if (q$type != "song" || file.exists(art_path(q, blur = TRUE))) next
  o <- jsonlite::fromJSON(sprintf("https://open.spotify.com/oembed?url=https://open.spotify.com/track/%s", q$spotify))
  # oEmbed gives the 300px cover; Spotify's image ids differ only in the size code.
  img <- image_read(sub("ab67616d00001e02", "ab67616d0000b273", o$thumbnail_url))
  image_write(img, art_path(q), format = "jpeg", quality = 90)
  # Shrink, blur and grow: nothing of the cover survives but its colours.
  blur <- image_resize(image_blur(image_resize(img, "48x48"), 0, 6), "640x640!")
  image_write(blur, art_path(q, blur = TRUE), format = "jpeg", quality = 85)
  message("art ", q$id, " · ", o$title)
}
