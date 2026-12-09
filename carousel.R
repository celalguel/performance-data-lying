# =========================================================================
# Builds the LinkedIn carousel (1080 x 1350 px slides + one PDF)
# Run after R/analysis.R:  Rscript R/carousel.R
# =========================================================================
library(ggplot2)
library(grid)
source("R/theme.R")
dir.create("carousel", showWarnings = FALSE)

res <- readRDS("figures/results.rds")
d_pub <- res$res1$mean_d_published

# ---- text-only slides ---------------------------------------------------
text_slide <- function(...) {
  ggplot() + xlim(0, 1) + ylim(0, 1) + theme_void() +
    theme(plot.background = element_rect(fill = col$bg, colour = NA),
          plot.margin = margin(0, 0, 0, 0)) + list(...)
}
txt <- function(x, y, label, size, colour = col$text, face = "bold", lh = 1.05, hjust = 0)
  annotate("text", x = x, y = y, label = label, size = size, colour = colour,
           family = font, fontface = face, lineheight = lh, hjust = hjust, vjust = 1)

cover <- text_slide(
  txt(0.07, 0.93, "PSYCHOLOGY  x  DATA", 10, col$truth),
  txt(0.07, 0.87, "Your\nperformance\ndata is\nlying to you.", 40, lh = 0.95),
  txt(0.07, 0.43, "3 statistical traps that make weak effects\nlook like breakthroughs. And one thing\nthat actually holds up.", 13, col$muted, "plain", 1.2),
  txt(0.07, 0.25, "0.05", 36, col$truth),
  txt(0.425, 0.225, "\u2192", 24, col$muted, "plain"),
  txt(0.56, 0.25, sprintf("%.2f", d_pub), 36, col$lie),
  txt(0.07, 0.135, "true effect", 10, col$muted, "plain"),
  txt(0.56, 0.135, "what gets published\n(simulated)", 10, col$muted, "plain", 1.1),
  txt(0.93, 0.05, "swipe \u2192", 11, col$text, "bold", hjust = 1)
)

questions <- text_slide(
  txt(0.07, 0.93, "THE TAKEAWAY", 10, col$truth),
  txt(0.07, 0.87, "Before you trust\na number, ask\nthree questions.", 25, lh = 1.0),
  txt(0.07, 0.56, "1", 30, col$lie), txt(0.19, 0.55, "How big is the effect?\nNot just: is it significant?", 14, lh = 1.2),
  txt(0.07, 0.38, "2", 30, col$lie), txt(0.19, 0.37, "How many people? Was the\nanalysis planned in advance?", 14, lh = 1.2),
  txt(0.07, 0.20, "3", 30, col$lie), txt(0.19, 0.19, "Has anyone repeated it,\nwith people like yours?", 14, lh = 1.2)
)

cta <- text_slide(
  txt(0.07, 0.93, "OPEN CODE", 10, col$truth),
  txt(0.07, 0.87, "Every chart here\ncomes from code\nyou can rerun.", 25, lh = 1.0),
  txt(0.07, 0.56, "github.com/celalguel/\nperformance-data-lying", 14, col$truth, "bold", 1.2),
  txt(0.07, 0.38, "Which metric at work\ndo you trust\nthe most?", 21, lh = 1.05),
  txt(0.07, 0.14, "Tell me in the comments.\nI read every one.", 12, col$muted, "plain", 1.2)
)

save_slide(cover,     "carousel/tmp_cover.png")
save_slide(questions, "carousel/tmp_questions.png")
save_slide(cta,       "carousel/tmp_cta.png")

# ---- order of the carousel ---------------------------------------------
slides <- c("carousel/tmp_cover.png",
            "figures/05_feedback_paradox.png",
            "figures/01_publication_filter.png",
            "figures/02_small_samples.png",
            "figures/03_peeking.png",
            "figures/04_ego_depletion.png",
            "figures/06_routines.png",
            "carousel/tmp_questions.png",
            "carousel/tmp_cta.png")
n <- length(slides)

draw_slide <- function(i) {
  img <- png::readPNG(slides[i])
  grid.newpage()
  grid.raster(img, width = unit(1, "npc"), height = unit(1, "npc"))
  # slide counter, bottom right (cover already has "swipe")
  if (i > 1) grid.text(sprintf("%d / %d", i, n), x = unit(1, "npc") - unit(70, "pt"),
                       y = unit(28, "pt"), just = c("right", "bottom"),
                       gp = gpar(fontfamily = font, fontsize = 20, col = col$muted))
}

for (i in seq_len(n)) {
  ragg::agg_png(sprintf("carousel/slide_%02d.png", i), width = 1080, height = 1350,
                res = 72, background = col$bg)
  draw_slide(i); dev.off()
}

# one PDF for LinkedIn's "document" post type
cairo_pdf("carousel/performance_data_lying_carousel.pdf", width = 1080 / 72,
          height = 1350 / 72, onefile = TRUE, family = font)
for (i in seq_len(n)) draw_slide(i)
dev.off()
file.remove(list.files("carousel", "^tmp_", full.names = TRUE))
