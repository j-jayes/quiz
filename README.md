# The Grandpas' Quiz 🎃

Halloween pub quiz for Jonas & Jonathan's joint 30th (31 October 2026).

Everything comes from `questions.yml`: the slides, the answers and the answer sheet.
Flip `use: true` / `use: false` to swap questions. Each round needs exactly its `count` in use.

```bash
Rscript R/check.R                 # counts, answers, image files
Rscript R/maps.R                  # silhouettes, Tradle bars, pin maps (needs data/, see below)
Rscript R/illustrate.R            # tie-break pictures via Gemini; only draws missing ones (~$0.07 each)
Rscript R/logos.R                 # logos round: assets/logos/<logo>.svg minus its `blank:` elements
Rscript R/albums.R                # 2011 music round: album-cover grids from iTunes, prints each `cover:`
Rscript R/songart.R               # each song's album cover from Spotify, sharp and blurred
Rscript R/previews.R              # prints the iTunes preview for any song missing `preview:`
quarto render quiz.qmd            # the deck -> quiz.html
quarto render answer-sheet.qmd    # print 6 copies, double-sided -> answer-sheet.pdf
quarto render handouts.qmd        # picture clues, print 6 copies double-sided -> handouts.pdf
quarto render review.qmd          # every question, used or not, each followed by its answer -> review.html
Rscript R/publish.R               # after rendering quiz.qmd: docs/index.html + the assets it uses, for GitHub Pages
```

- **Music:** click 🎵 on a song's slide to play its official 30-second iTunes preview (`preview:`,
  found by `Rscript R/previews.R`), click again to pause; changing slide stops it. It plays in the
  page, so it needs internet but no login. The speaker view (press `S`) shows each song and artist.
  Behind each song's question is its album cover, blurred beyond recognition; the answer slide
  shows it sharp (`assets/music/`, from Spotify's oEmbed for the same track). The `spotify:` ids
  are kept for the playlists.
- **Online:** GitHub Pages serves `docs/` from `main` at https://j-jayes.github.io/quiz/. The site is
  public even though the repo is private, answers included. To update it: render, `Rscript R/publish.R`,
  commit `docs/` and push; Pages rebuilds in a minute or two.
- **Rounds:** Geography, Music, Back to 2011 and History & Sport, ten questions each; the one tie-break
  is in an appendix after the winner slide. Rounds with `use: false` (The Music of 2011, Say What
  You See, Lost for Words, Halloween) are spare banks to swap from; they needn't be full.
- **Answer sheet:** one A4 sheet, double-sided.
- **Picture handouts:** each round's picture clues on a page, numbered, without the questions, so
  teams can study them before the questions come up. Two sheets per team, printed double-sided:
  Geography (blank back) with round 1, then Back to 2011 with the Nobel faces on the back with
  round 3. `new_sheet: true` on a round starts a new sheet. Posters and album grids keep their
  title covers.
- **Say What You See:** `photo: <name>` tiles are real photos at `assets/rebus/<name>.jpg`, found via
  Bing Images and centre-cropped to 600x600 squares. Not licensed for publishing; fine for the party.
- **Tie-break pictures:** two versions of each tile are drawn. `pick: 2` on a tile uses the other one.
  To redraw a tile, delete its PNGs and rerun `R/illustrate.R`. The Gemini key goes in `.env`.
- **Logos:** the SVGs come from Wikimedia (Commons or en.wikipedia `Special:FilePath/<file>`).
  Each question's `blank:` lists XPaths (no namespaces, e.g. `(//path)[3]`) of the lettering to delete.
- **Posters:** `img:` shows a picture; `cover:` boxes (`[left, top, width, height]` in % of the picture)
  hide the title and names until the answer slide. Posters are from impawards.com (`<name>_xlg.jpg`).
- **Who's this? (sport):** `parts:` gives a question labelled answer blanks (Sport, Team, Name);
  `example:` puts a worked example on its own teal slide first. Photos from Wikimedia Commons:
  Isabella Wranå by FISU (CC BY 3.0), Temba Bavuma by Michael Sherman (CC BY 3.0, the sign
  behind him is covered), Kai Havertz by Bryan Berlin / WikiPortraits (CC BY-SA 4.0).
- **Map data:** `curl -L https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_50m_admin_0_countries.geojson -o data/ne_50m_admin_0_countries.geojson`
- **On the day**, re-check every question marked `ts: true` (time-sensitive). The SA v Australia
  Test at Newlands ends on the 31st.

Theme: `_extensions/spooky-quiz` (also PR'd to j-jayes/slides).
