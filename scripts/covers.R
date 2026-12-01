# Regenerates the sea level and UFC cover images in the site's palette.
# Run from the portfolio root: Rscript scripts/covers.R
suppressPackageStartupMessages({
	library(tidyverse)
	library(forecast)
})

bg <- "#0a1f15"
grid_col <- "#1f4130"
text_col <- "#edf5ee"
muted <- "#9db8a6"
leaf <- "#8fe388"
gold <- "#e9c46a"

cover_theme <- theme_minimal(base_size = 15) +
	theme(
		plot.background = element_rect(fill = bg, colour = NA),
		panel.background = element_rect(fill = bg, colour = NA),
		panel.grid.major = element_line(colour = grid_col, linewidth = 0.4),
		panel.grid.minor = element_blank(),
		axis.text = element_text(colour = muted),
		axis.title = element_text(colour = muted),
		plot.title = element_text(colour = text_col, face = "bold", size = 24),
		plot.subtitle = element_text(colour = muted, size = 14, margin = margin(b = 14)),
		plot.title.position = "plot",
		plot.margin = margin(28, 32, 20, 28)
	)

# Sea level ---------------------------------------------------------------
sea_csv <- "~/Desktop/Projects/PSTAT174FP/data/Data_Fully_Refined.csv"
climate <- read.csv(sea_csv)
gmsl <- ts(climate[[2]], start = c(1880, 1), frequency = 12)
fit <- Arima(gmsl, order = c(1, 1, 1), seasonal = list(order = c(1, 1, 1), period = 12))
fc <- forecast(fit, h = 12, level = 95)

history <- tibble(t = as.numeric(time(gmsl)), y = as.numeric(gmsl))
ahead <- tibble(
	t = as.numeric(time(fc$mean)), y = as.numeric(fc$mean),
	lo = as.numeric(fc$lower), hi = as.numeric(fc$upper)
)

sea <- ggplot(history, aes(t, y)) +
	geom_hline(yintercept = 0, colour = grid_col, linewidth = 0.8) +
	geom_area(fill = leaf, alpha = 0.12) +
	geom_line(colour = leaf, linewidth = 0.9) +
	geom_ribbon(data = ahead, aes(ymin = lo, ymax = hi), fill = gold, alpha = 0.35) +
	geom_line(data = ahead, colour = gold, linewidth = 1.4) +
	annotate("text", x = 1995, y = 75, label = "+264 mm since 1880",
		colour = gold, fontface = "bold", size = 7, hjust = 1) +
	annotate("segment", x = 2012, xend = 2023.5, y = 105, yend = 92,
		colour = gold, linewidth = 0.7, arrow = arrow(length = unit(0.18, "cm"))) +
	annotate("text", x = 2011, y = 106, label = "12-month forecast",
		colour = gold, size = 4.6, hjust = 1) +
	scale_x_continuous(breaks = seq(1880, 2020, 20), expand = expansion(mult = c(0.01, 0.02))) +
	labs(
		title = "Global mean sea level, 1880–2024",
		subtitle = "Monthly GMSL in mm, with a SARIMA(1,1,1)×(1,1,1)[12] 12-month forecast and 95% interval",
		x = NULL, y = "mm"
	) +
	cover_theme

ggsave("src/content/projects/sea-level-time-series/cover.png", sea,
	width = 10.24, height = 6.4, dpi = 200, bg = bg)

# UFC ---------------------------------------------------------------------
ufc <- tibble(
	model = factor(c("Logistic regression", "XGBoost", "Coin flip"),
		levels = rev(c("Logistic regression", "XGBoost", "Coin flip"))),
	acc = c(0.604, 0.591, 0.5),
	fill = c(leaf, gold, grid_col)
)

ufc_plot <- ggplot(ufc, aes(acc, model, fill = fill)) +
	geom_col(width = 0.62) +
	geom_text(aes(label = scales::percent(acc, accuracy = 0.1)),
		hjust = -0.15, colour = text_col, fontface = "bold", size = 6.5) +
	scale_fill_identity() +
	scale_x_continuous(labels = scales::percent, limits = c(0, 0.7), expand = c(0, 0)) +
	labs(
		title = "Who wins the fight?",
		subtitle = "Accuracy on 154 held-out fights from May 2023 onward",
		x = NULL, y = NULL
	) +
	cover_theme +
	theme(
		panel.grid.major.y = element_blank(),
		axis.text.y = element_text(colour = text_col, face = "bold", size = 15)
	)

ggsave("src/content/projects/ufc-predictions/cover.png", ufc_plot,
	width = 10.24, height = 6.4, dpi = 200, bg = bg)
