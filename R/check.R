# Self-check for questions.yml. Run before rendering: Rscript R/check.R
source("R/quiz.R")

need <- function(ok, id, msg) if (!isTRUE(ok)) stop(id, ": ", msg, call. = FALSE)

rounds <- read_rounds(used_only = FALSE)
ids <- unlist(lapply(rounds, function(r) vapply(r$questions, `[[`, "", "id")))
need(!anyDuplicated(ids), ids[anyDuplicated(ids)], "duplicate id")

for (r in rounds) {
  for (q in r$questions) {
    need(q$type %in% c("mc", "order", "song", "rebus", "open"), q$id, "unknown type")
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
    if (q$type %in% c("rebus", "open")) need(!is.null(q$answer), q$id, "needs an answer")
    if (q$type == "rebus") need(length(q$tiles) > 0, q$id, "rebus needs tiles")
  }

  used <- Filter(function(q) isTRUE(q$use), r$questions)
  if (!isTRUE(r$tiebreak)) need(length(used) == r$count, r$id, sprintf("%d in use, want %d", length(used), r$count))
  for (q in used) {
    files <- c(map_path(q),
      unlist(lapply(q$tiles, function(t) if (!is.null(t$img)) tile_path(t))),
      regmatches(unlist(q$options), regexpr("assets/[^)]+", unlist(q$options))))
    for (f in files) need(file.exists(f), q$id, paste("missing", f))
  }
}

music <- Filter(function(r) r$id == "music", read_rounds())[[1]]$questions
cats <- table(vapply(music, `[[`, "", "cat"))
need(identical(as.integer(cats[c("female", "other")]), c(5L, 5L)), "music", "want 5 female and 5 other in use")
need(any(grepl("Kanye", vapply(music, `[[`, "", "artist"))), "music", "no Kanye")

cat("questions.yml OK:", paste(vapply(read_rounds(), function(r) sprintf("%s %d", r$id, length(r$questions)), ""), collapse = ", "), "\n")
