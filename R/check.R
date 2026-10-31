# Self-check for questions.yml. Run before rendering: Rscript R/check.R
source("R/quiz.R")

need <- function(ok, id, msg) if (!isTRUE(ok)) stop(id, ": ", msg, call. = FALSE)

rounds <- read_rounds(used_only = FALSE)
ids <- unlist(lapply(rounds, function(r) vapply(r$questions, `[[`, "", "id")))
need(!anyDuplicated(ids), ids[anyDuplicated(ids)], "duplicate id")

for (r in rounds) {
  for (q in r$questions) {
    need(q$type %in% c("mc", "order", "song", "rebus", "open", "match"), q$id, "unknown type")
    if (q$type == "mc") {
      need(length(q$options) %in% 2:4, q$id, "mc needs 2-4 options")
      need(q$answer %in% LETTERS[seq_along(q$options)], q$id, "answer is not one of the options")
    }
    if (q$type == "order") {
      seq <- strsplit(q$answer, " ")[[1]]
      need(length(q$options) == 4 && setequal(seq, LETTERS[1:4]) && length(seq) == 4,
        q$id, "order answer must use A B C D once each")
    }
    if (q$type == "song") need(!is.null(q$title) && !is.null(q$artist), q$id, "song needs title and artist")
    if (q$type == "song" && isTRUE(q$use)) need(!is.null(q$preview), q$id, "no `preview:` to play (Rscript R/previews.R)")
    if (q$type %in% c("rebus", "open")) need(!is.null(q$answer), q$id, "needs an answer")
    if (q$type == "rebus") need(length(q$tiles) > 0, q$id, "rebus needs tiles")
    if (q$type == "match") {
      prizes <- vapply(q$groups, function(g) g$prize %||% "", "")
      need(length(prizes) %in% 2:6 && all(nzchar(prizes)) && !anyDuplicated(prizes), q$id, "match needs 2-6 groups, each with its own prize")
      need(all(unlist(lapply(q$groups, function(g) vapply(g$people, function(p) all(c("name", "img", "flag") %in% names(p)), NA)))),
        q$id, "each person needs a name, img and flag")
    }
    need(all(lengths(q$cover) == 4), q$id, "each cover is [left, top, width, height] in %")
  }

  used <- Filter(function(q) isTRUE(q$use), r$questions)
  # A spare round (`use: false`) is a bank to swap from, so it needn't be full.
  if (!isTRUE(r$tiebreak) && !isFALSE(r$use)) need(length(used) == r$count, r$id, sprintf("%d in use, want %d", length(used), r$count))
  for (q in used) {
    files <- c(map_path(q), logo_path(q), logo_path(q, blank = FALSE), q$img, q$example$img, art_path(q), art_path(q, blur = TRUE),
      unlist(lapply(q$tiles, function(t) if (!is.null(t$photo)) photo_path(t) else if (!is.null(t$img)) tile_path(t))),
      unlist(lapply(q$groups, function(g) lapply(g$people, function(p) c(p$img, p$flag)))),
      regmatches(unlist(q$options), regexpr("assets/[^)]+", unlist(q$options))))
    for (f in files) need(file.exists(f), q$id, paste("missing", f))
  }
}

need(!any(vapply(read_rounds(), function(r) isFALSE(r$use), NA)), "rounds", "a `use: false` round is in the deck")

# Skipped when the song round is swapped out for its spare.
for (r in Filter(function(r) r$id == "music", read_rounds())) {
  cats <- table(vapply(r$questions, `[[`, "", "cat"))
  need(identical(as.integer(cats[c("female", "other")]), c(5L, 5L)), "music", "want 5 female and 5 other in use")
  need(any(grepl("Kanye", vapply(r$questions, `[[`, "", "artist"))), "music", "no Kanye")
}

cat("questions.yml OK:", paste(vapply(read_rounds(), function(r) sprintf("%s %d", r$id, length(r$questions)), ""), collapse = ", "), "\n")
