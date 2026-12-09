# Shared visual style for all figures --------------------------------------
library(ggplot2)

col <- list(
  bg    = "#0B0D12",   # near-black background
  panel = "#141821",
  grid  = "#232836",
  text  = "#F4F5F7",
  muted = "#8B92A1",
  lie   = "#FF5A4E",   # what the data *seems* to say
  truth = "#38E2A6",   # what is actually true
  ghost = "#3A4050"    # everything that never got published
)

font <- "Inter"

theme_lie <- function(base = 30) {
  theme_minimal(base_size = base, base_family = font) +
    theme(
      plot.background  = element_rect(fill = col$bg, colour = NA),
      panel.background = element_rect(fill = col$bg, colour = NA),
      panel.grid.major = element_line(colour = col$grid, linewidth = 0.4),
      panel.grid.minor = element_blank(),
      text        = element_text(colour = col$text),
      axis.text   = element_text(colour = col$muted, size = rel(0.7)),
      axis.title  = element_text(colour = col$muted, size = rel(0.7)),
      plot.title  = element_text(face = "bold", size = rel(1.55), lineheight = 1.02,
                                 margin = margin(b = 14)),
      plot.subtitle = element_text(colour = col$muted, size = rel(0.82), lineheight = 1.2,
                                   margin = margin(b = 30)),
      plot.caption  = element_text(colour = col$muted, size = rel(0.5), hjust = 0,
                                   lineheight = 1.2, margin = margin(t = 24)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      plot.margin = margin(70, 70, 50, 70),
      legend.position = "none"
    )
}

# LinkedIn feed images: 1080 x 1350 px (4:5 portrait) ---------------------
save_slide <- function(plot, file, w = 1080, h = 1350) {
  ggsave(file, plot, device = ragg::agg_png, width = w, height = h,
         units = "px", dpi = 72, bg = col$bg)
}
