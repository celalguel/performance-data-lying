# =========================================================================
# Your performance data is lying to you
# Three simulations + one reality check, in R
# Run from the project root:  Rscript R/analysis.R
# =========================================================================

library(ggplot2)
library(dplyr)
library(tidyr)
source("R/theme.R")
dir.create("figures", showWarnings = FALSE)
set.seed(2026)

# -------------------------------------------------------------------------
# 1) THE PUBLICATION FILTER
#    A tiny true effect (d = 0.05). 20,000 small studies (n = 30 per group).
#    Only "wins" (p < .05, effect in the hoped-for direction) get published,
#    presented, or rolled out.
# -------------------------------------------------------------------------
simulate_studies <- function(true_d, n, k) {
  # draw group means and SDs directly from their sampling distributions:
  # same result as simulating raw data, just much faster
  m1 <- rnorm(k, true_d, 1 / sqrt(n))
  m0 <- rnorm(k, 0,      1 / sqrt(n))
  s1 <- sqrt(rchisq(k, n - 1) / (n - 1))
  s0 <- sqrt(rchisq(k, n - 1) / (n - 1))
  sp <- sqrt((s1^2 + s0^2) / 2)
  d  <- (m1 - m0) / sp
  t  <- (m1 - m0) / (sp * sqrt(2 / n))
  p  <- 2 * pt(-abs(t), df = 2 * n - 2)
  tibble(d = d, p = p, published = p < .05 & d > 0)
}

true_d <- 0.05
sim1   <- simulate_studies(true_d, n = 30, k = 20000)

res1 <- sim1 |>
  summarise(share_published   = mean(published),
            mean_d_all        = mean(d),
            mean_d_published  = mean(d[published]))
res1$inflation <- res1$mean_d_published / true_d
print(res1)

fig1 <- ggplot(sim1, aes(d, fill = published)) +
  geom_histogram(binwidth = 0.04, boundary = 0, colour = col$bg, linewidth = 0.2) +
  scale_fill_manual(values = c(`FALSE` = col$ghost, `TRUE` = col$lie)) +
  geom_vline(xintercept = true_d, colour = col$truth, linewidth = 1.6) +
  geom_vline(xintercept = res1$mean_d_published, colour = col$lie,
             linewidth = 1.6, linetype = "22") +
  annotate("label", x = true_d, y = Inf, vjust = 1.3, hjust = 1.05,
           label = sprintf("Reality\nd = %.2f", true_d),
           family = font, fontface = "bold", size = 9, colour = col$truth,
           fill = col$bg, label.size = 0, lineheight = 0.95) +
  annotate("label", x = res1$mean_d_published, y = Inf, vjust = 1.3, hjust = -0.08,
           label = sprintf("What gets\npublished\nd = %.2f", res1$mean_d_published),
           family = font, fontface = "bold", size = 9, colour = col$lie,
           fill = col$bg, label.size = 0, lineheight = 0.95) +
  scale_x_continuous(limits = c(-1.1, 1.3), breaks = seq(-1, 1.2, 0.5)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.25))) +
  labs(title = sprintf("A tiny effect looks\n%.0fx bigger once you\nonly report the wins",
                       floor(res1$inflation)),
       subtitle = sprintf(paste0("20,000 simulated studies of an effect that is almost zero.\n",
                                 "Only the %.0f%% that \"worked\" get published (red)."),
                          100 * res1$share_published),
       x = "Measured effect size (Cohen's d)", y = NULL,
       caption = "Simulation: true d = 0.05, n = 30 per group, published if p < .05 and d > 0.") +
  theme_lie(34) +
  theme(axis.text.y = element_blank(), panel.grid.major.y = element_blank())

save_slide(fig1, "figures/01_publication_filter.png")

# -------------------------------------------------------------------------
# 2) SMALL SAMPLES MAKE IT WORSE
#    Same filter, different sample sizes, two true effects.
# -------------------------------------------------------------------------
grid2 <- expand_grid(true_d = 0.20,
                     n      = c(10, 15, 20, 30, 50, 75, 100, 150, 200, 300, 500, 800))

sim2 <- grid2 |>
  rowwise() |>
  mutate(published_d = {
    s <- simulate_studies(true_d, n, 20000)
    mean(s$d[s$published])
  }) |>
  ungroup() |>
  mutate(inflation = published_d / true_d)
print(sim2, n = Inf)

lab2 <- sim2 |> filter(n %in% c(10, 30, 100))
fig2 <- ggplot(sim2, aes(n, published_d)) +
  geom_hline(yintercept = 0.20, colour = col$truth, linewidth = 1.4, linetype = "22") +
  annotate("text", x = 10, y = 0.20, vjust = 1.8, hjust = 0,
           label = "The truth: d = 0.20", family = font, size = 9,
           colour = col$truth, fontface = "bold") +
  geom_line(colour = col$lie, linewidth = 2.4) +
  geom_point(colour = col$lie, size = 5) +
  geom_text(data = lab2, aes(label = sprintf("%.2f  (%.1fx)", published_d, inflation)),
            hjust = -0.18, vjust = -0.4, family = font, size = 8.5,
            colour = col$lie, fontface = "bold") +
  scale_x_log10(breaks = c(10, 30, 100, 300, 800)) +
  scale_y_continuous(limits = c(0, 1.3), breaks = seq(0, 1.2, 0.3)) +
  labs(title = "Small studies are\nthe best liars",
       subtitle = "A real but small effect (d = 0.20). Red = average effect\namong the studies that \"worked\".",
       x = "People per group (log scale)", y = "Published effect size (d)",
       caption = "Simulation: 20,000 studies per point, published if p < .05 and d > 0.") +
  theme_lie(34)

save_slide(fig2, "figures/02_small_samples.png")

# -------------------------------------------------------------------------
# 3) PEEKING AT A/B TESTS
#    Two identical versions (no real difference). 10% conversion in both.
#    500 users per arm per day for 30 days. The team checks every day and
#    stops as soon as p < .05.
# -------------------------------------------------------------------------
n_tests <- 10000; days <- 30; per_day <- 500; rate <- 0.10

conv_a <- matrix(rbinom(n_tests * days, per_day, rate), n_tests, days)
conv_b <- matrix(rbinom(n_tests * days, per_day, rate), n_tests, days)
cum_a  <- t(apply(conv_a, 1, cumsum)); cum_b <- t(apply(conv_b, 1, cumsum))
n_cum  <- per_day * seq_len(days)
n_mat  <- matrix(n_cum, n_tests, days, byrow = TRUE)
p_pool <- (cum_a + cum_b) / (2 * n_mat)
z      <- (cum_b / n_mat - cum_a / n_mat) / sqrt(p_pool * (1 - p_pool) * 2 / n_mat)
pval   <- 2 * pnorm(-abs(z))

false_alarm <- function(check_days) mean(apply(pval[, check_days, drop = FALSE] < .05, 1, any))

peeks <- tibble(checks = c(1, 2, 3, 5, 10, 15, 30)) |>
  rowwise() |>
  mutate(false_alarm = false_alarm(unique(round(seq(days, 1, length.out = checks))))) |>
  ungroup()
print(peeks)

fig3 <- ggplot(peeks, aes(factor(checks), false_alarm)) +
  geom_col(aes(fill = checks == 1), width = 0.72) +
  scale_x_discrete(labels = c("1\n(end)", "2", "3", "5", "10", "15", "30\n(daily)")) +
  geom_text(aes(label = scales::percent(false_alarm, accuracy = 1)), vjust = -0.5,
            family = font, fontface = "bold", size = 9, colour = col$text) +
  scale_fill_manual(values = c(`TRUE` = col$truth, `FALSE` = col$lie)) +
  scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Check your A/B test\nevery day and you'll\n\"find\" a winner that\ndoesn't exist",
       subtitle = "Chance of a false winner when both versions are identical,\nby how often you check and stop at p < .05.",
       x = "How many times you check in 30 days", y = NULL,
       caption = "Simulation: 10,000 A/B tests, 10% conversion in both arms, 500 users per arm per day.") +
  theme_lie(34) +
  theme(panel.grid.major.x = element_blank(), axis.text.y = element_blank(),
        panel.grid.major.y = element_blank())

save_slide(fig3, "figures/03_peeking.png")

# -------------------------------------------------------------------------
# 4) REALITY CHECK: EGO DEPLETION ("willpower is a battery")
#    Published literature vs. large preregistered replications.
# -------------------------------------------------------------------------
eff <- read.csv("data/published_effects.csv")
ego <- eff |>
  filter(topic == "ego_depletion") |>
  mutate(label = c("2010: published studies\n(198 experiments)",
                   "2016: preregistered\n23 labs, N = 2,141",
                   "2021: preregistered\n36 labs, N = 3,531"),
         label = factor(label, rev(label)),
         kind  = c("published", "replication", "replication"))

fig4 <- ggplot(ego, aes(estimate, label, colour = kind)) +
  geom_vline(xintercept = 0, colour = col$muted, linewidth = 0.8) +
  geom_errorbarh(aes(xmin = ci_low, xmax = ci_high), height = 0, linewidth = 2.5) +
  geom_point(size = 9) +
  geom_text(aes(label = sprintf("d = %.2f", estimate)), vjust = -1.4,
            family = font, fontface = "bold", size = 9) +
  scale_colour_manual(values = c(published = col$lie, replication = col$truth)) +
  scale_x_continuous(limits = c(-0.15, 0.8)) +
  labs(title = "\"Willpower runs out\":\nthe effect that shrank\nby 90%+",
       subtitle = "Ego depletion, before and after large\npreregistered replications.",
       x = "Effect size (Cohen's d) with 95% CI", y = NULL,
       caption = "Sources: Hagger et al. 2010, Psychological Bulletin; Hagger et al. 2016,\nPerspectives on Psych. Science; Vohs et al. 2021, Psychological Science.") +
  theme_lie(34) +
  theme(axis.text.y = element_text(colour = col$text, size = rel(0.85), hjust = 0,
                                   lineheight = 1.1),
        panel.grid.major.y = element_blank())

save_slide(fig4, "figures/04_ego_depletion.png")

# -------------------------------------------------------------------------
# 5) THE FEEDBACK PARADOX (Kluger & DeNisi, 1996)
#    607 effect sizes. Average effect d = 0.41, but over 38% were negative.
# -------------------------------------------------------------------------
waffle <- expand_grid(y = 10:1, x = 1:10) |>
  mutate(i = row_number(), worse = i <= 38)

fig5 <- ggplot(waffle, aes(x, y, fill = worse)) +
  geom_tile(width = 0.86, height = 0.86) +
  scale_fill_manual(values = c(`TRUE` = col$lie, `FALSE` = col$ghost)) +
  coord_equal() +
  labs(title = "More than 1 in 3\nfeedback interventions\nmade performance worse",
       subtitle = "607 effects from 131 papers. On average feedback helps (d = 0.41),\nbut in 38% of cases people performed worse afterwards.",
       caption = "Source: Kluger & DeNisi 1996, Psychological Bulletin, 119(2), 254-284.\nEach square = 1% of effects.") +
  theme_lie(34) +
  theme(axis.text = element_blank(), axis.title = element_blank(),
        panel.grid.major = element_blank(), panel.grid.minor = element_blank())

save_slide(fig5, "figures/05_feedback_paradox.png")

# -------------------------------------------------------------------------
# 6) WHAT HOLDS UP: PRE-PERFORMANCE ROUTINES
# -------------------------------------------------------------------------
rout <- eff |>
  filter(topic == "routines") |>
  mutate(label = factor(c("Without pressure", "Under pressure"),
                        c("Under pressure", "Without pressure")))

fig6 <- ggplot(rout, aes(estimate, label)) +
  geom_vline(xintercept = 0, colour = col$muted, linewidth = 0.8) +
  geom_errorbarh(aes(xmin = ci_low, xmax = ci_high), height = 0, linewidth = 2.5,
                 colour = col$truth) +
  geom_point(size = 9, colour = col$truth) +
  geom_text(aes(label = sprintf("g = %.2f", estimate)), vjust = -1.4,
            family = font, fontface = "bold", size = 9, colour = col$truth) +
  scale_x_continuous(limits = c(-0.1, 1.3)) +
  labs(title = "What survives:\na routine before\nthe big moment",
       subtitle = "Pre-performance routines, meta-analysis of 33 articles.\nEvidence is mostly from sport; the CI under pressure is wide.",
       x = "Effect size (Hedges' g) with 95% CI", y = NULL,
       caption = "Source: Rupprecht, Tran & Gröpel 2021, International Review of\nSport and Exercise Psychology.") +
  theme_lie(34) +
  theme(axis.text.y = element_text(colour = col$text, size = rel(0.85)),
        panel.grid.major.y = element_blank())

save_slide(fig6, "figures/06_routines.png")

# save key numbers for the post and the README
saveRDS(list(res1 = res1, sim2 = sim2, peeks = peeks), "figures/results.rds")
