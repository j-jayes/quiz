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
quarto render quiz.qmd            # the deck -> quiz.html
quarto render answer-sheet.qmd    # A5 booklet with the picture clues -> answer-sheet.pdf
quarto render review.qmd          # every question, used or not, each followed by its answer -> review.html
```

- **Music:** click 🎵 on a song's slide to play it from `start`, click again to pause; changing slide
  pauses it. It plays the `spotify:` track through a transparent Spotify embed, so nothing gives the
  song away. Full tracks need the browser logged in to Spotify (otherwise 30-second previews), and
  an internet connection. The speaker view (press `S`) shows each song, artist and start time.
- **Rounds:** Geography, Music, Back to 2011 and History & Sport, ten questions each; the one tie-break
  is in an appendix after the winner slide. Rounds with `use: false` (The Music of 2011, Say What
  You See, Lost for Words, Halloween) are spare banks to swap from; they needn't be full.
- **Answer sheet:** an A5 booklet, 8 pages. Print 6 copies with the print dialog's *Booklet*
  setting (two A4 sheets each, double-sided, fold in half). Picture questions print their picture
  (maps, flags, album covers, posters with the names hidden, the Nobel faces) next to the answer
  lines; teams still read the questions off the screen.
- **Say What You See:** `photo: <name>` tiles are real photos at `assets/rebus/<name>.jpg`, found via
  Bing Images and centre-cropped to 600x600 squares. Not licensed for publishing; fine for the party.
- **Tie-break pictures:** two versions of each tile are drawn. `pick: 2` on a tile uses the other one.
  To redraw a tile, delete its PNGs and rerun `R/illustrate.R`. The Gemini key goes in `.env`.
- **Logos:** the SVGs come from Wikimedia (Commons or en.wikipedia `Special:FilePath/<file>`).
  Each question's `blank:` lists XPaths (no namespaces, e.g. `(//path)[3]`) of the lettering to delete.
- **Posters:** `img:` shows a picture; `cover:` boxes (`[left, top, width, height]` in % of the picture)
  hide the title and names until the answer slide. Posters are from impawards.com (`<name>_xlg.jpg`).
- **Map data:** `curl -L https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_50m_admin_0_countries.geojson -o data/ne_50m_admin_0_countries.geojson`
- **On the day**, re-check every question marked `ts: true` (time-sensitive). The SA v Australia
  Test at Newlands ends on the 31st.

Theme: `_extensions/spooky-quiz` (also PR'd to j-jayes/slides).
