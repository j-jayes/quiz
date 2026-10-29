# Draws assets/maps/<id>.png for every question with a `map:` entry (free, so
# the whole bank is drawn, not just the finals). Rscript R/maps.R
source("R/quiz.R")
library(sf)
library(ggplot2)
sf_use_s2(FALSE)

pumpkin <- "#FF6F08"; bone <- "#FFF4E0"; aubergine <- "#363039"
dark2 <- c("#1B9E77", "#D95F02", "#7570B3", "#E7298A")
world <- st_read("data/ne_50m_admin_0_countries.geojson", quiet = TRUE)

save <- function(p, id, w = 8, h = 6) {
  ggsave(sprintf("assets/maps/%s.png", id), p, width = w, height = h, dpi = 150, bg = "transparent")
}

silhouette <- function(m) {
  shape <- world[world$NAME == m$silhouette, ]
  stopifnot(nrow(shape) == 1)
  if (!is.null(m$crop)) {
    shape <- st_crop(shape, xmin = m$crop[1], xmax = m$crop[2], ymin = m$crop[3], ymax = m$crop[4])
  }
  # Equal-area projection centred on the country, so nothing is stretched.
  c <- st_coordinates(st_centroid(st_geometry(shape)))
  shape <- st_transform(shape, sprintf("+proj=laea +lon_0=%f +lat_0=%f", c[1], c[2]))
  ggplot(shape) + geom_sf(fill = pumpkin, colour = bone, linewidth = 1) + theme_void()
}

tradle <- function(m) {
  d <- data.frame(label = vapply(m$tradle, `[[`, "", 1), pct = vapply(m$tradle, function(x) as.numeric(x[[2]]), 0))
  d$label <- factor(d$label, rev(d$label))
  ggplot(d, aes(pct, label)) +
    geom_col(fill = pumpkin, width = 0.75) +
    geom_text(aes(label = paste0(pct, "%")), hjust = -0.15, colour = bone, size = 12) +
    scale_x_continuous(expand = expansion(mult = c(0, 0.35))) +
    theme_void(base_size = 34) +
    theme(axis.text.y = element_text(colour = bone, hjust = 1, margin = margin(r = 10)))
}

pins <- function(m) {
  r <- m$region
  d <- data.frame(lon = vapply(m$pins, `[[`, 0, 1), lat = vapply(m$pins, `[[`, 0, 2), letter = LETTERS[1:4])
  ggplot() +
    geom_sf(data = world, fill = "#5a4f5f", colour = bone, linewidth = 0.25) +
    geom_point(data = d, aes(lon, lat, fill = letter), shape = 21, size = 16, colour = bone, stroke = 1.5) +
    geom_text(data = d, aes(lon, lat, label = letter), colour = "white", size = 9, fontface = "bold") +
    scale_fill_manual(values = dark2, guide = "none") +
    coord_sf(xlim = r[1:2], ylim = r[3:4], expand = FALSE) +
    theme_void()
}

dir.create("assets/maps", showWarnings = FALSE)
for (r in read_rounds(used_only = FALSE)) for (q in r$questions) {
  m <- q$map
  if (is.null(m)) next
  p <- if (!is.null(m$silhouette)) silhouette(m) else if (!is.null(m$tradle)) tradle(m) else pins(m)
  save(p, q$id)
  message("drew ", q$id)
}
