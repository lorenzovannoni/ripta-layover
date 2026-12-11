# Explore how long layovers are (minutes between trips in the same run)
# Runs the pipeline first so the chains table exists.
source("run_analysis.R")

chains %>%
  filter(layover <= 120) %>%
  ggplot(aes(x = layover)) +
  geom_histogram(binwidth = 2)

quantile(chains$layover, c(0.5, 0.9, 0.95, 0.99), na.rm = TRUE)
sum(chains$layover > 60, na.rm = TRUE)