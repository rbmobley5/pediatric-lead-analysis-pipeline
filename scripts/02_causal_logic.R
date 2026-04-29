library(ggdag)
library(ggplot2)

# Define the DAG
lead_dag <- dagify(
  Lead ~ Age + SES + Housing_Age,
  Housing_Age ~ SES,
  # Add manual coordinates here:
  coords = list(
    x = c(Age = 1, SES = 1, Housing_Age = 2, Lead = 3),
    y = c(Age = 1, SES = 3, Housing_Age = 2, Lead = 2)
  ),
  labels = c(
    "Lead" = "Blood Lead Level",
    "Age" = "Child's Age",
    "SES" = "Socioeconomic Status",
    "Housing_Age" = "Age of Housing"
  ),
  exposure = "Age",
  outcome = "Lead"
)

# Plot the DAG
ggdag_status(lead_dag, use_labels = "label", text = FALSE) +
  theme_dag() +
  theme(legend.position = "none")

# Save it
ggsave("output/lead_dag.png", width = 6, height = 4)
