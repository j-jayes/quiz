// Spooky Quiz answer sheet: white page for the printer, pumpkin band on top.
#let ink = rgb("#363039")
#let pumpkin = rgb("#FF6F08")
#let purple = rgb("#872FE0")
#let slime = rgb("#89E031")
#let emoji-font = ("Segoe UI Emoji",)

#let spooky(title: none, subtitle: none, doc) = {
  set page(
    margin: (x: 1.6cm, top: 2.7cm, bottom: 1.3cm),
    background: {
      place(top, rect(width: 100%, height: 2.1cm, fill: pumpkin))
      place(top + left, dx: 1.6cm, dy: 0.45cm,
        text(font: "Creepster", size: 26pt, fill: white, stroke: 0.4pt + ink)[#title])
      place(top + right, dx: -1.6cm, dy: 0.6cm,
        text(font: emoji-font, size: 22pt)[🦇 🎃 👻])
      place(bottom + left, dx: 0.6cm, dy: -0.5cm, text(font: emoji-font, size: 14pt)[🕸️])
      place(bottom + right, dx: -0.6cm, dy: -0.5cm, text(font: emoji-font, size: 14pt)[🕷️])
    },
    footer: context align(center, text(size: 8pt, fill: ink.lighten(40%))[
      #subtitle · page #counter(page).display()
    ]),
  )
  set text(font: ("Special Elite",) + emoji-font, size: 10.5pt, fill: ink)
  show heading: set text(font: "Creepster", weight: "regular", fill: pumpkin)
  show heading.where(level: 1): it => block(above: 1.1em, below: 0.6em,
    text(size: 20pt, stroke: 0.3pt + purple, it.body))
  doc
}

// Building blocks the answer sheet is generated from (R/quiz.R).
#let blank(w) = box(width: w, height: 1.3em, stroke: (bottom: 0.6pt + ink))
#let qn(n) = box(width: 2.4em, text(font: "Creepster", size: 13pt, fill: pumpkin)[#n])
#let letter(l) = box(width: 1.7em, height: 1.7em, radius: 50%, stroke: 0.8pt + ink,
  align(center + horizon, l))
#let qrow(n, body) = block(below: 0.6em, grid(columns: (2.4em, 1fr), align: horizon + left, qn(n), body))

// Picture handouts (handouts.qmd): each round's picture clues, numbered, two to a row;
// `wide` ones (the Nobel boxes) take the whole row.
#let handout(..cells) = grid(columns: (1fr, 1fr), column-gutter: 0.5cm, row-gutter: 0.5cm,
  ..cells.pos().map(((n, p, wide)) => grid.cell(colspan: if wide { 2 } else { 1 },
    grid(columns: (2.4em, 1fr), align: top + left, qn(n), p))))
// A picture scaled to fit w x h. `covers` ([left, top, width, height] in %) hide names
// as on the slides; `dark` backs pictures drawn in light ink for the slides.
#let pic(path, covers: (), dark: false, w: 7.4cm, h: 4.8cm) = context {
  let s = measure(image(path))
  let k = calc.min(w / s.width, h / s.height)
  let (w, h) = (s.width * k, s.height * k)
  box(fill: if dark { ink } else { none }, inset: if dark { 5pt } else { 0pt }, radius: 5pt, box(width: w, height: h, {
    image(path, width: w, height: h)
    for c in covers {
      place(top + left, dx: c.at(0) / 100 * w, dy: c.at(1) / 100 * h,
        rect(width: c.at(2) / 100 * w, height: c.at(3) / 100 * h, stroke: 0.5pt + ink,
          fill: gradient.linear(..color.map.rainbow), align(center + horizon, text(fill: white, weight: "bold")[?])))
    }
  }))
}
// Options that are pictures (flags), lettered, two to a row.
#let choices(..opts) = grid(columns: 2, column-gutter: 1em, row-gutter: 0.8em, ..opts.pos().enumerate().map(((i, o)) =>
  stack(spacing: 4pt, letter("ABCD".at(i)), image(o.at(0), height: 1.7cm), text(size: 8pt, o.at(1)))))
// Matching: each group of people in a lettered box.
#let person(img, name, flag) = box(width: 3cm, stack(spacing: 4pt,
  image(img, width: 3cm, height: 3.8cm, fit: "cover"),
  text(size: 9pt)[#box(image(flag, height: 0.8em)) #name]))
#let group(l, ..people) = box(stroke: 1pt + ink, radius: 6pt, inset: 6pt,
  stack(spacing: 6pt, letter(l), stack(dir: ltr, spacing: 6pt, ..people.pos())))

#let mc(n, k: 4) = qrow(n, stack(dir: ltr, spacing: 1.4em, ..("A", "B", "C", "D").slice(0, k).map(letter)))
#let order(n) = qrow(n, stack(dir: ltr, spacing: 0.4em,
  blank(2.6em), [→], blank(2.6em), [→], blank(2.6em), [→], blank(2.6em),
  h(1.2em), text(size: 8pt, fill: ink.lighten(40%))[first → last]))
// Taller than the other rows: rebus answers are whole phrases.
#let open(n, lines: 1) = qrow(n, stack(..range(lines).map(_ => box(height: 2.2em, align(bottom, blank(100%))))))
#let song(n) = qrow(n, grid(columns: (auto, 1fr, auto, 1fr), gutter: 0.5em, align: bottom,
  [Song], blank(100%), [Artist], blank(100%)))
// Labelled blanks, a point each: Sport ___ Team ___ Name ___.
#let parts(n, labels) = qrow(n, grid(columns: (auto, 1fr) * labels.len(), gutter: 0.5em, align: bottom,
  ..labels.map(l => ([#l], blank(100%))).flatten()))
// A prize next to each box letter.
#let match(n, k: 6) = qrow(n, grid(columns: (auto, 1fr) * 3, column-gutter: 0.5em, row-gutter: 0.8em, align: bottom,
  ..("A", "B", "C", "D", "E", "F").slice(0, k).map(l => (letter(l), blank(100%))).flatten()))
#let score(max) = align(right, text(size: 10pt)[Round score: #box(width: 3em, stroke: (bottom: 0.6pt + ink)) / #max])
#let team-box() = block(width: 100%, inset: 10pt, radius: 8pt, stroke: 1.2pt + pumpkin,
  [Team name: #blank(70%)])
