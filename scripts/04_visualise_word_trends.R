#!/usr/bin/env Rscript

library(tidyverse)

# Arg: clean_dir
args <- commandArgs(trailingOnly = TRUE)
clean_dir <- ifelse(length(args) >= 1, args[1], "clean")
dir.create(clean_dir, showWarnings = FALSE, recursive = TRUE)

tokens <- read_tsv(file.path(clean_dir, "title_tokens.tsv"), show_col_types = FALSE)
cat("Loaded", nrow(tokens), "token rows\n")

tokens <- tokens %>%
  mutate(year = as.integer(year)) %>%
  filter(!is.na(year))

stems_of_interest <- c("game", "internet", "smartphon", "social", "media", "addict")

tokens_interest <- tokens %>%
  filter(word_stem %in% stems_of_interest)

titles_per_stem_year <- tokens_interest %>%
  distinct(PMID, year, word_stem) %>%
  count(year, word_stem, name = "n_titles")

titles_per_year <- tokens %>%
  distinct(PMID, year) %>%
  count(year, name = "total_titles")

stem_trends <- titles_per_stem_year %>%
  left_join(titles_per_year, by = "year") %>%
  mutate(prop_titles = n_titles / total_titles)

p <- stem_trends %>%
  ggplot(aes(x = year, y = prop_titles, colour = word_stem)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.5) +
  labs(
    title = "Trends in key technology-addiction-related words in article titles over time",
    x = "Publication year",
    y = "Proportion of titles mentioning word stem",
    colour = "Word stem"
  ) +
  theme_minimal()

output_plot <- file.path(clean_dir, "word_trends_titles.png")
ggsave(output_plot, p, width = 8, height = 5, dpi = 300)
cat("Saved plot to", output_plot, "\n")
