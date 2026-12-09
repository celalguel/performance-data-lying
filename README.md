# Your performance data is lying to you

Three statistical traps that make weak effects look like breakthroughs, simulated in R, plus a reality check with published research.

![Publication filter](figures/01_publication_filter.png)

## The question

Productivity advice, HR dashboards and A/B tests all rest on numbers. How often do those numbers overstate what is really going on, and why?

## What's inside

| # | Trap | Setup | Result |
|---|---|---|---|
| 1 | **Only reporting the wins** | 20,000 simulated studies, true effect d = 0.05, n = 30 per group; "published" if p < .05 and d > 0 | Published effects average **d = 0.63**, about **12x** the truth. Only 4% of studies make it through. |
| 2 | **Small samples** | Same filter, true effect d = 0.20, 10 to 800 people per group | With 10 per group the published effect is **1.18 (5.9x)**; with 800 per group it is 0.20, the truth. |
| 3 | **Peeking at A/B tests** | 10,000 tests of two identical versions (10% conversion), 500 users per arm per day for 30 days, stop at the first p < .05 | False winners: **5%** with one check at the end, **28%** with daily checks. |

And two reality checks from published research (numbers in [`data/published_effects.csv`](data/published_effects.csv)):

- **Ego depletion ("willpower runs out")**: d = 0.62 across 198 published experiments (Hagger et al., 2010), then d = 0.04 and d = 0.06 in large preregistered replications with 23 and 36 labs (Hagger et al., 2016; Vohs et al., 2021).
- **Feedback**: across 607 effects, feedback interventions improve performance on average (d = 0.41), but over 38% of effects were negative (Kluger & DeNisi, 1996).
- **What holds up**: pre-performance routines, g = 0.64 without pressure and g = 0.70 under pressure (Rupprecht, Tran & Gröpel, 2021). Most of this evidence comes from sport, and the interval under pressure is wide (0.24 to 1.16).

## Figures

| | |
|---|---|
| ![](figures/05_feedback_paradox.png) | ![](figures/02_small_samples.png) |
| ![](figures/03_peeking.png) | ![](figures/04_ego_depletion.png) |

The full LinkedIn carousel is in [`carousel/`](carousel/) (9 slides, 1080 x 1350 px, plus a PDF).

## Limitations

- Simulations 1 to 3 are deliberately simple models. Real research and real A/B tests have more going on (several outcomes, flexible analyses, honest null results that do get published). The direction of the bias is robust; the exact size depends on the assumptions.
- The "published only if significant" filter is an extreme case. In reality some null results are published, which shrinks the inflation.
- Ego depletion and feedback numbers are taken from the original papers, not re-analysed from raw data.
- The routines meta-analysis is mostly from sport. Whether it transfers to presentations or pitches at work is plausible but not directly tested.

## Reproduce

```bash
Rscript R/analysis.R   # simulations + figures/
Rscript R/carousel.R   # carousel/ slides and PDF
```

Packages: `ggplot2`, `dplyr`, `tidyr`, `scales`, `ragg`, `png`. Font: [Inter](https://rsms.me/inter/) (falls back to the default font if missing). Seed is fixed (`set.seed(2026)`), so results are identical on every run.

## Sources

- Hagger, M. S., Wood, C., Stiff, C., & Chatzisarantis, N. L. D. (2010). Ego depletion and the strength model of self-control: A meta-analysis. *Psychological Bulletin, 136*(4), 495–525. https://pubmed.ncbi.nlm.nih.gov/20565167/
- Hagger, M. S., et al. (2016). A multilab preregistered replication of the ego-depletion effect. *Perspectives on Psychological Science, 11*(4), 546–573. https://doi.org/10.1177/1745691616652873
- Kluger, A. N., & DeNisi, A. (1996). The effects of feedback interventions on performance. *Psychological Bulletin, 119*(2), 254–284. https://doi.org/10.1037/0033-2909.119.2.254
- Rupprecht, Tran, & Gröpel (2021). The effectiveness of pre-performance routines in sports: A meta-analysis. *International Review of Sport and Exercise Psychology.* https://doi.org/10.1080/1750984X.2021.1944271
- Vohs, K. D., et al. (2021). A multisite preregistered paradigmatic test of the ego-depletion effect. *Psychological Science, 32*(10), 1566–1581. https://doi.org/10.1177/0956797621989733
