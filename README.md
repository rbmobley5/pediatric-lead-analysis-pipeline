# Pediatric Environmental Health: NHANES Lead Exposure Analysis

## Project Overview
This repository contains a reproducible analytical pipeline investigating the association between blood lead levels and developmental markers in U.S. children (ages 6–17). Using data from the National Health and Nutrition Examination Survey (NHANES), this project demonstrates the application of complex survey sampling weights to generate nationally representative health estimates.

## Technical Skills Demonstrated
* **Complex Survey Design:** Implementation of strata (`SDMVSTRA`), clusters (`SDMVPSU`), and probability weights (`WTMEC2YR`) using the `survey` package in R.
* **Data Integration:** Automated acquisition and merging of CDC laboratory and demographic datasets.
* **Statistical Modeling:** Execution of weighted Generalized Linear Models (GLMs) and Taylor Series Linearization for robust variance estimation.
* **Reproducible Research:** Version-controlled workflow with structured directory management and R Markdown reporting.

## Repository Structure
- `data/`: Placeholder for NHANES .XPT files (excluded from version control per data privacy best practices).
- `scripts/`: R scripts for data acquisition, cleaning, and weighted analysis.
- `output/`: Generated visualizations of blood lead distributions and regression trends.

## Data Source
Data is sourced from the CDC/NCHS National Health and Nutrition Examination Survey (2015-2016 Cycle). 
- **Demographics:** [DEMO_J]
- **Laboratory:** [PBCD_J]

## How to Use
1. Clone this repository.
2. Ensure the `survey`, `haven`, and `tidyverse` packages are installed.
3. Run `scripts/01_nhanes_lead_analysis.R` to reproduce the findings and visualizations.