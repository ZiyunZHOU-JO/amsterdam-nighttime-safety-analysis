# Amsterdam Nighttime Safety Statistical Analysis

This repository contains an exploratory statistical analysis workflow for investigating relationships between neighbourhood-level safety indicators and urban activity indicators in Amsterdam.

The project uses R to clean public urban datasets, run batch linear regression models, apply multiple-testing correction, and generate regression plots for selected safety-related variables.

## Research Focus

This analysis explores how urban activity patterns and related indicators may be associated with perceived safety, victimization, nuisance, and other neighbourhood-level safety outcomes.

The workflow is particularly relevant to research on:

- nighttime urban safety
- public space and perceived safety
- urban activity indicators
- POI-related urban analysis
- neighbourhood-level statistical modelling
- exploratory regression analysis

## Repository Structure

```text
amsterdam-nighttime-safety-analysis/
│
├── README.md
├── data/
│   └── data_amsterdam_wijk_safety_activities.csv
├── scripts/
│   └── 01_regression_analysis.R
├── outputs/
│   ├── all_regression_results.csv
│   ├── significant_regression_results.csv
│   ├── crime_related_regression_results.csv
│   ├── sexual_assault_regression_results.csv
│   └── regression_plots/
└── figures/
```

## Data Source

The dataset used in this project is derived from publicly available Amsterdam open data. It includes neighbourhood-level indicators related to safety, victimization, nuisance, urban activities, and related spatial or socioeconomic variables.

For reproducibility, place the cleaned CSV file in the `data/` folder and name it:

```text
data_amsterdam_wijk_safety_activities.csv
```

If the full dataset is not included in this repository, users should retrieve the original data from the official Amsterdam Open Data portal and adapt the preprocessing steps accordingly.

## Methods

The R workflow includes:

1. Loading and cleaning the dataset
2. Replacing blank values and placeholder symbols with `NA`
3. Removing columns that contain only missing values
4. Converting analytical variables to numeric format
5. Imputing missing numeric values using column means
6. Running batch linear regression models
7. Applying False Discovery Rate correction for multiple testing
8. Exporting regression result tables
9. Generating regression plots automatically

## Requirements

The analysis uses the following R packages:

```r
install.packages(c("dplyr", "ggplot2"))
```

## How to Run

From the project root folder, run:

```r
source("scripts/01_regression_analysis.R")
```

The script will generate CSV result files and regression plots in the `outputs/` folder.

## Notes

This project is intended as an exploratory statistical analysis rather than a causal inference model. The regression results should be interpreted as associations between variables, not as evidence of direct causal relationships.
