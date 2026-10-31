# Finds the official 30-second iTunes preview for each song in use (and each question
# with a `spotify:` track) that has no `preview:` yet, and prints the line to add.
# The slides play these in place (player.html). Rscript R/previews.R
source("R/quiz.R")

for (r in read_rounds()) for (q in r$questions) {
  if (is.null(q$spotify) || !is.null(q$preview)) next
  title <- q$track %||% q$title
  artist <- sub(" ft[.].*", "", q$track_artist %||% q$artist)
  x <- jsonlite::fromJSON(sprintf("https://itunes.apple.com/search?term=%s&entity=song&country=gb&limit=25",
    URLencode(paste(sub("!$", "", title), artist))))$results
  # The studio recording: the title and artist match, and it isn't a demo, live take or remix.
  ok <- startsWith(tolower(x$trackName), tolower(sub("!$", "", title))) &
    grepl(tolower(strsplit(artist, " ")[[1]][1]), tolower(x$artistName), fixed = TRUE) &
    !grepl("demo|live|remix|karaoke|instrumental|acoustic", paste(x$trackName, x$collectionName), ignore.case = TRUE) &
    !is.na(x$previewUrl)
  if (!any(ok)) { message(q$id, ": no preview found for ", title, " · ", artist); next }
  i <- which(ok)[1]
  message(sprintf("%s: %s · %s (%s)\n  preview: %s", q$id, x$trackName[i], x$artistName[i], x$collectionName[i], x$previewUrl[i]))
}
