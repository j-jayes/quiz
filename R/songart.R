# Album art for each song: Spotify's 640px cover of the track's own album, from its
# oEmbed, plus a blurred copy for the question slide. Only fetches missing covers;
# redraws every blurred copy. Rscript R/songart.R
source("R/quiz.R")
library(magick)

dir.create("assets/music", showWarnings = FALSE)
for (r in read_rounds(used_only = FALSE)) for (q in r$questions) {
  if (q$type != "song") next
  if (!file.exists(art_path(q))) {
    o <- jsonlite::fromJSON(sprintf("https://open.spotify.com/oembed?url=https://open.spotify.com/track/%s", q$spotify))
    # oEmbed gives the 300px cover; Spotify's image ids differ only in the size code.
    image_write(image_read(sub("ab67616d00001e02", "ab67616d0000b273", o$thumbnail_url)), art_path(q), format = "jpeg", quality = 90)
    message("art ", q$id, " · ", o$title)
  }
  # Enough to recognise the cover's shapes and colours, not to read its lettering.
  image_write(image_blur(image_read(art_path(q)), 0, q$blur %||% 20), art_path(q, blur = TRUE), format = "jpeg", quality = 85)
}
