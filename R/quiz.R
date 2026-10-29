# Turns questions.yml into reveal.js slides (quiz.qmd) and Typst answer-sheet
# rows (answer-sheet.qmd). Both call this with `results: asis`.

`%||%` <- function(a, b) if (is.null(a)) b else a

read_rounds <- function(path = "questions.yml", used_only = TRUE) {
  rounds <- yaml::read_yaml(path)$rounds
  if (used_only) {
    for (i in seq_along(rounds)) {
      rounds[[i]]$questions <- Filter(function(q) isTRUE(q$use), rounds[[i]]$questions)
    }
  }
  rounds
}

map_path <- function(q) if (!is.null(q$map)) sprintf("assets/maps/%s.png", q$id)
# bananarama writes name-1.png, name-2.png; `pick: 2` on a tile chooses the other one.
tile_path <- function(t) sprintf("assets/illustrations/rebus/%s-%s.png", t$img, t$pick %||% 1)

fence <- function(class, body) sprintf("::: {%s}\n%s\n:::", class, paste(body, collapse = "\n\n"))

options_md <- function(q, reveal) {
  pics <- !is.null(map_path(q)) || all(unlist(q$options) == "")
  cls <- c(".options", if (pics) ".row", if (reveal && q$type == "mc") ".answered")
  cards <- vapply(seq_along(q$options), function(i) {
    hit <- reveal && q$type == "mc" && LETTERS[i] == q$answer
    fence(if (hit) ".opt .correct" else ".opt", if (q$options[[i]] == "") "&nbsp;" else q$options[[i]])
  }, "")
  fence(paste(cls, collapse = " "), cards)
}

rebus_md <- function(q) {
  tiles <- vapply(q$tiles, function(t) {
    if (!is.null(t$img)) sprintf("![](%s)", tile_path(t))
    else if (!is.null(t$op)) fence(".op", sprintf("<span>%s</span>", t$op)) # a bare "+" is a list item
    else fence(".txt", t$txt)
  }, "")
  fence(".rebus", tiles)
}

answer_md <- function(q) {
  txt <- switch(q$type,
    mc = NULL, # the highlighted card is the answer
    order = paste(strsplit(q$answer, " ")[[1]], collapse = " → "),
    song = sprintf("%s · %s", q$title, q$artist),
    q$answer
  )
  fact <- if (q$type == "song") sprintf("P3's no. %s of all time · %s", q$p300, q$year) else q$fact
  c(if (!is.null(txt)) fence(".answer", txt), if (!is.null(fact)) fence(".fact", fact))
}

question_md <- function(q, n, reveal) {
  label <- if (q$type == "song") "Song" else "Question"
  body <- switch(q$type,
    song = fence(".song", "🎵"),
    rebus = c(rebus_md(q), if (!is.null(q$clue)) fence(".prompt", q$clue)),
    open = fence(".prompt", q$q),
    c(fence(".prompt", q$q),
      if (!is.null(map_path(q))) fence(".qimg", sprintf("![](%s)", map_path(q))),
      options_md(q, reveal))
  )
  notes <- if (q$type == "song") {
    fence(".notes", sprintf("%s - %s (%s). Start at %s.", q$title, q$artist, q$year, q$start))
  }
  paste(c(
    sprintf("## {.q%s}", if (reveal) " .ans" else ""),
    fence(".qnum", paste(label, n)),
    body,
    if (reveal) answer_md(q),
    notes
  ), collapse = "\n\n")
}

round_slide <- function(title, body, bg = "#FF6F08") {
  sprintf('## %s {.round background-color="%s"}\n\n%s', title, bg, body)
}

deck <- function(rounds = read_rounds()) {
  out <- character()
  i <- 0
  for (r in rounds) {
    qs <- r$questions
    n <- seq_along(qs)
    asks <- mapply(question_md, qs, n, MoreArgs = list(reveal = FALSE))
    answers <- mapply(question_md, qs, n, MoreArgs = list(reveal = TRUE))
    if (isTRUE(r$tiebreak)) {
      out <- c(out, round_slide(paste(r$title, r$emoji), r$blurb, "#872FE0"), rbind(asks, answers))
      next
    }
    i <- i + 1
    out <- c(out,
      round_slide(sprintf("Round %d: %s %s", i, r$title, r$emoji), r$blurb),
      asks,
      round_slide("Pens down 🖊️", "Swap sheets with the team next to you 🎃"),
      round_slide(sprintf("Round %d: answers", i), r$title, "#872FE0"),
      answers
    )
  }
  cat(paste(out, collapse = "\n\n"), "\n")
}

sheet_row <- function(q, n) {
  switch(q$type,
    mc = sprintf("#mc(%d, k: %d)", n, length(q$options)),
    order = sprintf("#order(%d)", n),
    song = sprintf("#song(%d)", n),
    sprintf("#open(%d)", n)
  )
}

sheet <- function(rounds = read_rounds()) {
  typst <- function(x) paste0("```{=typst}\n", paste(x, collapse = "\n"), "\n```")
  out <- typst("#team-box()")
  i <- 0
  for (r in rounds) {
    rows <- mapply(sheet_row, r$questions, seq_along(r$questions))
    if (isTRUE(r$tiebreak)) {
      out <- c(out, sprintf("# %s %s", r$title, r$emoji), typst(rows))
      next
    }
    i <- i + 1
    points <- sum(vapply(r$questions, function(q) if (q$type == "song") 2 else 1, 0))
    out <- c(out,
      if (isTRUE(r$pagebreak)) typst("#pagebreak()"),
      sprintf("# Round %d · %s %s", i, r$title, r$emoji),
      typst(c(rows, sprintf("#score(%d)", points)))
    )
  }
  cat(paste(out, collapse = "\n\n"), "\n")
}
