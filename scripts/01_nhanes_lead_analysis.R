# 4/27/26
# Examination of blood lead levels across age groups
# Author: Robert B. Mobley, Ph.D.

# --- 1. Set up ---
library(haven)
library(tidyverse)
library(survey)
library(weights)
library(ggplot2)

# Ensure output directory exists
if(!dir.exists("output")) dir.create("output")

# --- 2. Data Acquisition ---
# Using the 2017-2018 Cycle
demo_url <- "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/DEMO_J.xpt"
lead_url <- "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/PBCD_J.xpt"

temp_demo <- tempfile(fileext = ".XPT")
temp_lead <- tempfile(fileext = ".XPT")

download.file(demo_url, temp_demo, mode = "wb")
download.file(lead_url, temp_lead, mode = "wb")

demo <- read_xpt(temp_demo)
lead_lab <- read_xpt(temp_lead)

# --- 3. Clean and Join ---
nhanes_data <- left_join(demo, lead_lab, by = "SEQN") %>%
  filter(RIDAGEYR >= 6 & RIDAGEYR <= 17) %>%
  select(
    id = SEQN,
    weight = WTMEC2YR,
    psu = SDMVPSU,
    strata = SDMVSTRA,
    age = RIDAGEYR,
    blood_lead = LBXBPB
  ) %>%
  drop_na(blood_lead, weight)

# --- 4. Initialize Survey Object ---
nhanes_design <- svydesign(
  id = ~psu,
  strata = ~strata,
  weights = ~weight,
  data = nhanes_data,
  nest = TRUE
)

# --- 5. The Analysis ---
# Calculate the weighted mean lead level in US children
result <- svymean(~blood_lead, nhanes_design)
print(result)

# Weighted GLM to show association with age
lead_model <- svyglm(blood_lead ~ age, design = nhanes_design)
summary(lead_model)

# --- 6. Plot 1: Distribution ---
pb_distribution_plot <- ggplot(nhanes_data) +
  geom_density(aes(x = blood_lead), color = "red", linetype = "dashed") + # Raw
  geom_density(aes(x = blood_lead, weight = weight), color = "blue") +   # Weighted
  theme_minimal() +
  labs(title = "Blood Lead Levels in U.S. Children (6-17)",
       subtitle = "Red (Dashed) = Unweighted | Blue (Solid) = Population Weighted",
       x = "Blood Lead Level (ug/dL)", y = "Density")

print(pb_distribution_plot)

# --- 7. Plot 2: Relationship (Manual Prediction Fix) ---
# We calculate the trend line math OUTSIDE of ggplot to avoid the atomic vector error.

# 1. Create prediction data
new_data <- data.frame(age = seq(6, 17, by = 1))
predictions <- predict(lead_model, newdata = new_data, type = "response", se.fit = TRUE)

# 2. Force the column names so ggplot can't miss them
plot_data <- data.frame(
  age = new_data$age,
  fit = as.numeric(predictions),
  se  = as.numeric(SE(predictions))
)

# 3. Create the Plot using 'fit' and 'se'
pb_age_plot <- ggplot() +
  geom_jitter(data = nhanes_data, aes(x = age, y = blood_lead), 
              alpha = 0.3, size = 0.5, color = "gray") +
  # We use 'fit' for the line and 'se' for the ribbon
  geom_ribbon(data = plot_data, aes(x = age, ymin = fit - 1.96*se, ymax = fit + 1.96*se), 
              fill = "darkgreen", alpha = 0.2) +
  geom_line(data = plot_data, aes(x = age, y = fit), 
            color = "darkgreen", size = 1.2) +
  theme_classic() +
  labs(title = "Lead Levels vs. Age (NHANES Weighted Trend)",
       subtitle = "Trend line and 95% CI calculated via svyglm",
       x = "Age (Years)", y = "Blood Lead (ug/dL)")

print(pb_age_plot)

# --- 8. Save Outputs ---

# Save Images
ggsave("output/pb_distribution_plot.png", pb_distribution_plot, width = 8, height = 6)
ggsave("output/pb_age_plot.png", pb_age_plot, width = 8, height = 6)

# Save Statistical Summary
sink("output/model_summary.txt")
cat("NHANES PEDIATRIC LEAD ANALYSIS\n")
cat("Weighted Mean Result:\n")
print(result)
cat("\nWeighted GLM: Blood Lead ~ Age (6-17)\n")
print(summary(lead_model))
sink()
