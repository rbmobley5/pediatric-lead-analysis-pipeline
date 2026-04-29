library(ggdag)
library(ggplot2)

# 1. Define DAG with HA for Housing Age
lead_dag <- dagify(
  Lead ~ Age + SES + HA,
  HA ~ SES,
  coords = list(
    x = c(Age = 1, SES = 2, HA = 3, Lead = 2),
    y = c(Age = 1, SES = 1, HA = 1, Lead = 2.5)
  ),
  exposure = "Age",
  outcome = "Lead"
)

# 2. Minimalist Plotting: No rectangles, text inside nodes only
pb_dag_plot <- ggdag_status(lead_dag, use_labels = NULL, text = FALSE) +
  # This puts 'Age', 'SES', 'HA', and 'Lead' directly inside the circles
  geom_dag_text(color = "white") + 
  theme_dag() +
  theme(legend.position = "none") +
  # Add padding so circles aren't cut off by the plot borders
  expand_limits(x = c(0.5, 3.5), y = c(0.5, 3.0))+
  labs(caption = "Directed Acyclic Graph (DAG) of Pediatric Lead Exposure. 
       HA = Housing Age; SES = Socioeconomic Status.") +
  theme(plot.caption = element_text(hjust = 0.5, italic = TRUE)) # Centers and italicizes

# 3. View and Save
print(pb_dag_plot)
ggsave("output/lead_dag.png", pb_dag_plot, width = 8, height = 5)
