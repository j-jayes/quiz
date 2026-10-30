# The Grandpas' Quiz 🎃

Halloween pub quiz for Jonas & Jonathan's joint 30th (31 October 2026).

Everything comes from `questions.yml`: the slides, the answers and the answer sheet.
Flip `use: true` / `use: false` to swap questions. Each round needs exactly its `count` in use.

```bash
Rscript R/check.R                 # counts, answers, image files
Rscript R/maps.R                  # silhouettes, Tradle bars, pin maps (needs data/, see below)
Rscript R/illustrate.R            # rebus pictures via Gemini; only draws missing ones (~$0.07 each)
Rscript R/logos.R                 # logos round: assets/logos/<logo>.svg minus its `blank:` elements
quarto render quiz.qmd            # the deck -> quiz.html
quarto render answer-sheet.qmd    # print 6 copies, double-sided -> answer-sheet.pdf
```

- **Music:** the speaker view (press `S`) shows each song, artist and the clip start time.
  Play from Spotify.
- **Rebus pictures:** two versions of each tile are drawn. `pick: 2` on a tile uses the other one.
  To redraw a tile, delete its PNGs and rerun `R/illustrate.R`. The Gemini key goes in `.env`.
- **Logos:** the SVGs come from Wikimedia (Commons or en.wikipedia `Special:FilePath/<file>`).
  Each question's `blank:` lists XPaths (no namespaces, e.g. `(//path)[3]`) of the lettering to delete.
- **Posters:** `img:` shows a picture; `cover:` boxes (`[left, top, width, height]` in % of the picture)
  hide the title and names until the answer slide. Posters are from impawards.com (`<name>_xlg.jpg`).
- **Map data:** `curl -L https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_50m_admin_0_countries.geojson -o data/ne_50m_admin_0_countries.geojson`
- **On the day**, re-check every question marked `ts: true` (time-sensitive). The SA v Australia
  Test at Newlands ends on the 31st.

Theme: `_extensions/spooky-quiz` (also PR'd to j-jayes/slides).
