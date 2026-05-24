# Script to analyse results_parsed.csv file
# Load necessary libraries

library(ggplot2)
library(dplyr)
library(tidyr)
library(stringr)
library(plotly)
library(RColorBrewer)

# Read the data
results_raw <- read.csv("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/results_parsed.csv", header=TRUE)

# check column names
print(colnames(results_raw))

# convert empty strings to NA
results_raw[results_raw == ""] <- NA

# Remove rows with missing key columns (n_celltypes, f1_valid, elapsed_time)
results <- results_raw |>
  filter(!is.na(n_celltypes) & !is.na(f1_valid) & !is.na(elapsed_time) & !is.na(state))

# # count how many runs have each state
# results |>
#   count(state) |>
#   arrange(desc(n))

# remove failed and cancelled runs
results <- results |>
  filter(stringr::str_detect(state, "^COMPLETED") | stringr::str_detect(state, "^TIMEOUT"))

# Convert n_celltypes to numeric
results$n_celltypes <- as.numeric(results$n_celltypes)

# # Filter to only include runs with 8 == n_celltypes
# for balanced it's 7
# results |>
#   count(n_celltypes) |>
#   arrange(desc(n)) 

# results <- results |>
#   filter(n_celltypes == 8)

# Convert elapsed_time to seconds
parse_elapsed <- function(x) {
  # Handles formats like "HH:MM:SS", "D-HH:MM:SS"
  if (is.na(x) || x == "") return(NA)
  if (grepl("-", x)) {
    # D-HH:MM:SS
    parts <- unlist(strsplit(x, "-"))
    days <- as.numeric(parts[1])
    hms <- parts[2]
    t <- as.numeric(as.POSIXct(hms, format="%H:%M:%S", tz="UTC")) - as.numeric(as.POSIXct("00:00:00", format="%H:%M:%S", tz="UTC"))
    return(days*86400 + t)
  } else {
    # HH:MM:SS
    t <- as.numeric(as.POSIXct(x, format="%H:%M:%S", tz="UTC")) - as.numeric(as.POSIXct("00:00:00", format="%H:%M:%S", tz="UTC"))
    return(t)
  }
}
results$elapsed_seconds <- sapply(results$elapsed_time, parse_elapsed)


# # Plot 00: f1_valid vs classifier
# ggplot(results, aes(x=as.factor(classifier), y=f1_valid))+
#   geom_boxplot(alpha=0) +
#   geom_jitter(width=0.2, alpha=0.5) +
#   labs(title="Validation F1 vs Classifier", x="Classifier", y="Validation F1") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_CLASSIFIER.png")


# # filter to only include runs classified by classifier "NN"
# results_NN <- results |>
#   filter(classifier == "NN")

# Ensure numeric columns are numeric
results$channels <- as.numeric(results$channels)
results$depth <- as.numeric(results$depth)
results$latent_dims <- as.numeric(results$latent_dims)
results$beta <- as.numeric(results$beta)
results$pose_dims <- as.numeric(results$pose_dims)
results$f1_valid <- as.numeric(results$f1_valid)

# # Plot 0: f1_valid vs learning
# ggplot(results, aes(x=as.factor(learning), y=f1_valid)) +
#   geom_boxplot(alpha=0) +
#   geom_jitter(color="tomato", width=0.2, alpha=0.5) +
#   labs(title="Validation F1 vs Learning Rate", x="Learning Rate", y="Validation F1", color="State") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_LEARNING.png")

# Plot 0b: f1_valid vs beta (effect of varying beta)
p <- ggplot(results, aes(x=as.factor(beta), y=f1_valid, color=as.factor(state))) +
  geom_boxplot(alpha=0) +
  geom_jitter(width=0.2, alpha=0.5) +
  labs(title="Validation F1 vs Beta", x="Beta", y="Validation F1", color="State") +
  theme_bw()
ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_BETA_col_STATE.png", plot = p)


# Plot 1: f1_valid vs channels
# ggplot(results, aes(x=as.factor(channels), y=f1_valid, color=as.factor(state))) +
#   geom_boxplot(alpha=0) +
#   geom_jitter(width=0.2, alpha=0.5) +
#   labs(title="Validation F1 vs Channels", x="Channels", y="Validation F1", color="State") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_CHANNELS_col_STATE.png")

# Plot 2: f1_valid vs channels (colored by latent_dims)
p <- ggplot(results, aes(x=as.factor(channels), y=f1_valid, color=latent_dims)) +
  geom_boxplot(alpha=0) +
  geom_jitter(width=0.2, alpha=0.5) +
  labs(title="Validation F1 vs Channels", x="Channels", y="Validation F1", color="Latent Dims") +
  theme_bw()
ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_CHANNELS_col_LAT-DIMS.png", plot = p)

# # Plot 3: f1_valid vs latent_dims
# ggplot(results_NN, aes(x=as.factor(latent_dims), y=f1_valid, color=as.factor(state))) +
#   geom_boxplot(alpha=0) +
#   geom_jitter(width=0.2, alpha=0.5) +
#   labs(title="Validation F1 vs Latent Dims", x="Latent Dims", y="Validation F1", color="State") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_LAT-DIMS_col_STATE.png")

# Plot 4: f1_valid vs latent_dims (colored by channels)
p <- ggplot(results, aes(x=as.factor(latent_dims), y=f1_valid, color=channels)) +
  geom_boxplot(alpha=0) +
  geom_jitter(width=0.2, alpha=0.5) +
  labs(title="Validation F1 vs Latent Dims", x="Latent Dims", y="Validation F1", color="Channels") +
  theme_bw()
ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_LAT-DIMS_col_CHANNELS.png", plot = p)

# Plot 5: f1_valid vs depth
p <- ggplot(results, aes(x=as.factor(depth), y=f1_valid, color=as.factor(state))) +
  geom_boxplot(alpha=0) +
  geom_jitter(width=0.2, alpha=0.5) +
  labs(title="Validation F1 vs Depth", x="Depth", y="Validation F1", color="State") +
  theme_bw()
ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_DEPTH_col_STATE.png", plot = p)



# ## Need new packages to LM plots
# # plot f1_valid against val_loss 
# ggplot(frecent, aes(x=val_Loss, y=f1_valid)) +
#   geom_point(alpha=0.5) +
#   geom_smooth(method="lm", se=FALSE, color="blue") +
#   labs(title="Validation F1 vs Validation Loss", x="Validation Loss", y="Validation F1") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_VAL_LOSS.png")

# # plot f1_valid vs val_Recon
# ggplot(frecent, aes(x=val_Recon, y=f1_valid)) +
#   geom_point(alpha=0.5) +
#   geom_smooth(method="lm", se=FALSE, color="blue") +
#   labs(title="Validation F1 vs Validation Reconstruction Loss", x="Validation Reconstruction Loss", y="Validation F1") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_VAL_RECON.png")

# # plot f1_valid against val_KLdiv
# ggplot(frecent, aes(x=val_KLdiv, y=f1_valid)) +
#   geom_point(alpha=0.5) +
#   geom_smooth(method="lm", se=FALSE, color="blue") +
#   labs(title="Validation F1 vs Validation KL Divergence", x="Validation KL Divergence", y="Validation F1") +
#   theme_bw()
# ggsave("/home/mtn1n22/affinity/experiments/optimisation-VAE-experiment/plots/F1_vs_VAL_KLDIV.png")

