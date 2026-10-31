# Turns questions.yml into reveal.js slides (quiz.qmd) and Typst answer-sheet
# rows (answer-sheet.qmd). Both call this with `results: asis`.

`%||%` <- function(a, b) if (is.null(a)) b else a

read_rounds <- function(path = "questions.yml", used_only = TRUE) {
  rounds <- yaml::read_yaml(path)$rounds
  if (used_only) {
    # A round with `use: false` is a spare, e.g. the alternative music round.
    rounds <- Filter(function(r) !isFALSE(r$use), rounds)
    for (i in seq_along(rounds)) {
      rounds[[i]]$questions <- Filter(function(q) isTRUE(q$use), rounds[[i]]$questions)
    }
  }
  rounds
}

map_path <- function(q) if (!is.null(q$map)) sprintf("assets/maps/%s.png", q$id)
# R/songart.R writes each song's album art and a blurred copy for its question slide.
art_path <- function(q, blur = FALSE) if (q$type == "song") sprintf("assets/music/%s%s.jpg", q$id, if (blur) "-blur" else "")
# bananarama writes name-1.png, name-2.png; `pick: 2` on a tile chooses the other one.
tile_path <- function(t) sprintf("assets/illustrations/rebus/%s-%s.png", t$img, t$pick %||% 1)
# Real photos for Say What You See, square-cropped to 600px.
photo_path <- function(t) sprintf("assets/rebus/%s.jpg", t$photo)
# R/logos.R writes <logo>-blank.svg, the logo with its words removed.
logo_path <- function(q, blank = TRUE) if (!is.null(q$logo)) sprintf("assets/logos/%s%s.svg", q$logo, if (blank) "-blank" else "")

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
    if (!is.null(t$photo)) sprintf("![](%s){.photo}", photo_path(t))
    else if (!is.null(t$img)) sprintf("![](%s)", tile_path(t))
    else if (!is.null(t$op)) fence(".op", sprintf("<span>%s</span>", t$op)) # a bare "+" is a list item
    else fence(".txt", t$txt)
  }, "")
  # Photo rows: up to six on a line, longer ones split evenly over two.
  n <- length(tiles)
  if (any(vapply(q$tiles, function(t) !is.null(t$photo), TRUE))) {
    return(fence(sprintf('.rebus style="--cols:%d"', if (n <= 6) n else ceiling(n / 2)), tiles))
  }
  fence(".rebus", tiles)
}

# Each group of winners in a lettered box; the answer slide names the prize instead.
match_md <- function(q, reveal) {
  boxes <- vapply(seq_along(q$groups), function(i) {
    g <- q$groups[[i]]
    people <- vapply(g$people, function(p) {
      fence(".person", c(sprintf("![](%s)", p$img), sprintf("![](%s){.flag} %s", p$flag, p$name)))
    }, "")
    label <- if (reveal) sprintf("%s · %s", LETTERS[i], g$prize) else LETTERS[i]
    fence(".group", c(sprintf("[%s]{.glabel}", label), people))
  }, "")
  fence(".groups", boxes)
}

# WordArt boxes over the names on a poster; `cover` boxes are [left, top, width, height] in %.
covers_md <- function(cover) {
  if (length(cover)) paste(vapply(cover, function(b) {
    sprintf('[?]{.cover style="left:%s%%;top:%s%%;width:%s%%;height:%s%%"}', b[[1]], b[[2]], b[[3]], b[[4]])
  }, ""), collapse = " ")
}

answer_md <- function(q) {
  txt <- switch(q$type,
    mc = NULL, # the highlighted card is the answer
    match = NULL, # the boxes are labelled
    order = paste(strsplit(q$answer, " ")[[1]], collapse = " → "),
    song = sprintf("%s · %s", q$title, q$artist),
    q$answer
  )
  c(if (!is.null(txt)) fence(".answer", txt), if (!is.null(q$fact)) fence(".fact", q$fact))
}

# A worked example on its own, differently coloured slide (`example:` on a question).
example_md <- function(e) {
  paste(c('## How it works 🕵️ {.round .example background-color="#1B9E77"}',
    "Three points a picture: the sport, the team and the name. For example:",
    fence(".qimg", sprintf("![](%s)", e$img)),
    fence(".answer", e$answer)), collapse = "

")
}

question_md <- function(q, n, reveal) {
  label <- if (q$type == "song") "Song" else "Question"
  # On a question slide, clicking 🎵 plays the track from `start` (spotify.html).
  play <- if (!reveal && !is.null(q$spotify)) {
    sprintf('.song .player data-track="%s" data-start="%s"', q$spotify, q$start %||% "0:00")
  }
  body <- switch(q$type,
    song = if (!reveal) fence(play %||% ".song", "🎵"), # the answer shows the cover instead
    rebus = c(rebus_md(q), if (!is.null(q$clue)) fence(".prompt", q$clue)),
    open = c(fence(".prompt", q$q),
      # The answer slide shows the logo with its words back.
      if (!is.null(q$logo)) fence(".qimg .logo", sprintf("![](%s)", logo_path(q, blank = !reveal))),
      if (!is.null(q$img)) fence(".qimg .poster", c(sprintf("![](%s)", q$img), if (!reveal) covers_md(q$cover))),
      if (!reveal && !is.null(q$plot)) fence(".fact", q$plot),
      if (!is.null(play)) fence(play, "🎵")),
    match = c(fence(".prompt", q$q),
      if (!reveal) fence(".prizes", paste(sort(vapply(q$groups, `[[`, "", "prize")), collapse = " · ")),
      match_md(q, reveal)),
    c(fence(".prompt", q$q),
      if (!is.null(map_path(q))) fence(".qimg", sprintf("![](%s)", map_path(q))),
      options_md(q, reveal))
  )
  notes <- if (q$type == "song") {
    fence(".notes", sprintf("%s - %s (%s). Start at %s.", q$title, q$artist, q$year, q$start))
  } else if (!is.null(q$notes)) fence(".notes", q$notes)
  # Songs: the album cover, blurred behind the question and whole behind the answer.
  bg <- if (q$type == "song") {
    sprintf(' background-image="%s" background-size="%s"', art_path(q, blur = !reveal), if (reveal) "contain" else "cover")
  }
  paste(c(
    if (!reveal && !is.null(q$example)) example_md(q$example),
    sprintf("## {.q%s%s}", if (reveal) paste0(" .ans", if (q$type == "song") " .art") else "", bg %||% ""),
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

# Every question in the bank, used or not, labelled with its id (review.qmd), for
# picking what to cut. Each question slide is followed by its answer.
review <- function(rounds = read_rounds(used_only = FALSE)) {
  out <- character()
  for (r in rounds) {
    qs <- r$questions
    used <- vapply(qs, function(q) isTRUE(q$use), NA)
    tags <- sprintf("%s · %s", vapply(qs, `[[`, "", "id"), ifelse(used, "IN", "spare"))
    out <- c(out,
      round_slide(paste(r$title, r$emoji), sprintf("%d questions · %d in use%s", length(qs), sum(used),
        if (isFALSE(r$use)) " · spare round" else "")),
      rbind(mapply(question_md, qs, tags, MoreArgs = list(reveal = FALSE)),
        mapply(question_md, qs, tags, MoreArgs = list(reveal = TRUE))))
  }
  cat(paste(out, collapse = "\n\n"), "\n")
}

# A question's picture clue for the handouts, as a Typst expression (NULL if none).
handout_pic <- function(q) {
  str <- function(x) sprintf('"%s"', x)
  if (q$type == "match") {
    return(sprintf("[%s]", paste(vapply(seq_along(q$groups), function(i) {
      people <- vapply(q$groups[[i]]$people, function(p) sprintf("person(%s, %s, %s)", str(p$img), str(p$name), str(p$flag)), "")
      sprintf("#group(%s, %s)", str(LETTERS[i]), paste(people, collapse = ", "))
    }, ""), collapse = " ")))
  }
  opts <- unlist(q$options)
  flags <- regmatches(opts, regexpr("assets/[^)]+", opts))
  if (length(flags)) {
    return(sprintf("choices(%s)", paste(sprintf("(%s, %s)", str(flags), str(trimws(sub(".*[}]", "", opts)))), collapse = ", ")))
  }
  path <- map_path(q) %||% q$img
  if (is.null(path)) return(NULL)
  covers <- if (length(q$cover)) sprintf(", covers: (%s,)", paste(vapply(q$cover, function(b) sprintf("(%s)", paste(b, collapse = ", ")), ""), collapse = ", "))
  sprintf("pic(%s%s, dark: %s)", str(path), covers %||% "", tolower(grepl("[.]png$", path)))
}

sheet_row <- function(q, n) {
  if (!is.null(q$parts)) return(sprintf("#parts(%d, (%s))", n, paste(sprintf('"%s"', q$parts), collapse = ", ")))
  switch(q$type,
    mc = sprintf("#mc(%d, k: %d)", n, length(q$options)),
    order = sprintf("#order(%d)", n),
    song = sprintf("#song(%d)", n),
    match = sprintf("#match(%d, k: %d)", n, length(q$groups)),
    # Multi-point answers (a film and its stars) get a second line.
    sprintf("#open(%d, lines: %d)", n, if (is.null(q$points)) 1 else 2)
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
    points <- sum(vapply(r$questions, function(q) q$points %||% if (q$type == "song") 2 else 1, 0))
    out <- c(out,
      if (isTRUE(r$pagebreak)) typst("#pagebreak()"),
      sprintf("# Round %d · %s %s", i, r$title, r$emoji),
      typst(c(rows, sprintf("#score(%d)", points)))
    )
  }
  cat(paste(out, collapse = "\n\n"), "\n")
}

# One page of picture clues per round that has any (handouts.qmd), handed out with the round.
# A `new_sheet: true` round starts a new sheet; the others print on the back of the last one.
handouts <- function(rounds = read_rounds()) {
  typst <- function(x) paste0("```{=typst}\n", x, "\n```")
  out <- character()
  i <- 0
  for (r in Filter(function(r) !isTRUE(r$tiebreak), rounds)) {
    i <- i + 1
    pics <- lapply(r$questions, handout_pic)
    n <- which(!vapply(pics, is.null, NA))
    if (!length(n)) next
    out <- c(out,
      if (length(out)) typst(sprintf("#pagebreak(%s)", if (isTRUE(r$new_sheet)) 'to: "odd"' else "")),
      sprintf("# Round %d · %s %s", i, r$title, r$emoji),
      # Matching boxes (the Nobels) take the whole width.
      typst(sprintf("#handout(%s)", paste(sprintf("(%d, %s, %s)", n, unlist(pics[n]),
        tolower(vapply(r$questions[n], function(q) q$type == "match", NA))), collapse = ", "))))
  }
  cat(paste(out, collapse = "\n\n"), "\n")
}
