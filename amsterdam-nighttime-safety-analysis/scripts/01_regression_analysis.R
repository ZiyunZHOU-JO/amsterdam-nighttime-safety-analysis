# Amsterdam Nighttime Safety Analysis
# Author: Ziyun Zhou
# Description:
# This script preprocesses neighbourhood-level safety and urban activity data,
# performs exploratory linear regression analysis, applies FDR correction,
# and generates regression plots for selected safety indicators.

# -----------------------------------------------------------------------------
# 1. Load required packages
# -----------------------------------------------------------------------------

library(dplyr)
library(ggplot2)

# -----------------------------------------------------------------------------
# 2. Load and clean data
# -----------------------------------------------------------------------------

# Use a relative path so the script can be run on other computers.
# Place the dataset in the data/ folder before running this script.
input_file <- "data/data_amsterdam_wijk_safety_activities.csv"

raw_data <- read.csv(input_file, stringsAsFactors = FALSE)

# Replace blank cells and "-" values with NA.
raw_data[raw_data == "-" | raw_data == ""] <- NA

# Remove columns that contain only missing values.
clean_data <- raw_data[, colSums(is.na(raw_data)) < nrow(raw_data)]

# Convert analytical indicator columns to numeric format.
# Adjust the column range if the structure of the input dataset changes.
clean_data[, 17:ncol(clean_data)] <- lapply(clean_data[, 17:ncol(clean_data)], as.numeric)

# Impute missing numeric values using the column mean.
clean_data[] <- lapply(clean_data, function(column) {
  if (is.numeric(column)) {
    column[is.na(column)] <- mean(column, na.rm = TRUE)
  }
  return(column)
})

# -----------------------------------------------------------------------------
# 3. Batch regression analysis across safety and urban activity indicators
# -----------------------------------------------------------------------------

# Define dependent and independent variables by column range.
# In this dataset, columns 17-94 are treated as dependent safety-related indicators,
# while columns 95-107 are treated as independent urban activity or POI indicators.
dependent_vars <- colnames(clean_data)[17:94]
independent_vars <- colnames(clean_data)[95:107]

regression_results <- data.frame(
  dependent_variable = character(),
  independent_variable = character(),
  r_squared = numeric(),
  p_value = numeric(),
  beta_value = numeric(),
  correlation_type = character(),
  stringsAsFactors = FALSE
)

for (dependent in dependent_vars) {
  for (independent in independent_vars) {
    model <- lm(clean_data[[dependent]] ~ clean_data[[independent]])
    model_summary <- summary(model)

    r_squared <- model_summary$r.squared
    p_value <- coef(model_summary)[2, "Pr(>|t|)"]
    beta_value <- coef(model)[2]
    correlation_type <- ifelse(beta_value > 0, "Positive", "Negative")

    regression_results <- rbind(
      regression_results,
      data.frame(
        dependent_variable = dependent,
        independent_variable = independent,
        r_squared = r_squared,
        p_value = p_value,
        beta_value = beta_value,
        correlation_type = correlation_type,
        stringsAsFactors = FALSE
      )
    )
  }
}

# Apply False Discovery Rate correction to account for multiple testing.
regression_results$adjusted_p_value <- p.adjust(regression_results$p_value, method = "fdr")

# Filter statistically significant and relatively stronger relationships.
significant_results <- regression_results %>%
  filter(adjusted_p_value < 0.05, r_squared > 0.10) %>%
  arrange(desc(r_squared))

# Filter regression results related to crime indicators.
crime_related_results <- regression_results %>%
  filter(grepl("Crime", dependent_variable, ignore.case = TRUE)) %>%
  arrange(desc(r_squared))

# Create output directory for tabular results.
if (!dir.exists("outputs")) {
  dir.create("outputs", recursive = TRUE)
}

write.csv(regression_results, "outputs/all_regression_results.csv", row.names = FALSE)
write.csv(significant_results, "outputs/significant_regression_results.csv", row.names = FALSE)
write.csv(crime_related_results, "outputs/crime_related_regression_results.csv", row.names = FALSE)

print(head(significant_results, 20))

# -----------------------------------------------------------------------------
# 4. Focused regression: sexual assault victimization indicator
# -----------------------------------------------------------------------------

sexual_assault_dependent <- "ams_data_2023_Victimization..sexual.assault...."
activity_vars <- colnames(clean_data)[97:ncol(clean_data)]

sexual_assault_results <- data.frame(
  independent_variable = character(),
  r_squared = numeric(),
  p_value = numeric(),
  adjusted_p_value = numeric(),
  beta_value = numeric(),
  stringsAsFactors = FALSE
)

for (independent in activity_vars) {
  model <- lm(clean_data[[sexual_assault_dependent]] ~ clean_data[[independent]])
  model_summary <- summary(model)

  sexual_assault_results <- rbind(
    sexual_assault_results,
    data.frame(
      independent_variable = independent,
      r_squared = model_summary$r.squared,
      p_value = coef(model_summary)[2, "Pr(>|t|)"],
      adjusted_p_value = NA,
      beta_value = coef(model)[2],
      stringsAsFactors = FALSE
    )
  )
}

sexual_assault_results$adjusted_p_value <- p.adjust(sexual_assault_results$p_value, method = "fdr")
sexual_assault_results <- sexual_assault_results %>% arrange(desc(r_squared))

write.csv(sexual_assault_results, "outputs/sexual_assault_regression_results.csv", row.names = FALSE)
print(head(sexual_assault_results, 20))

# -----------------------------------------------------------------------------
# 5. Multiple regression model for nuisance-related safety index
# -----------------------------------------------------------------------------

nuisance_model_data <- data.frame(
  dependent = clean_data$ams_data_2023_Safety.index..nuisance.by.people.index,
  clean_data[, 97:109]
)

nuisance_model <- lm(dependent ~ ., data = nuisance_model_data)
print(summary(nuisance_model))

# -----------------------------------------------------------------------------
# 6. Generate regression plots for sexual assault victimization indicator
# -----------------------------------------------------------------------------

plot_output_folder <- "outputs/regression_plots"
if (!dir.exists(plot_output_folder)) {
  dir.create(plot_output_folder, recursive = TRUE)
}

for (independent in activity_vars) {
  plot_data <- clean_data %>%
    filter(!is.na(.data[[independent]]), !is.na(.data[[sexual_assault_dependent]]))

  if (nrow(plot_data) == 0) {
    next
  }

  plot <- ggplot(plot_data, aes(x = .data[[independent]], y = .data[[sexual_assault_dependent]])) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm", se = TRUE) +
    labs(
      title = paste("Regression of", sexual_assault_dependent, "on", independent),
      x = independent,
      y = sexual_assault_dependent
    ) +
    theme_minimal()

  ggsave(
    filename = file.path(plot_output_folder, paste0(independent, "_regression_plot.png")),
    plot = plot,
    width = 8,
    height = 6
  )
}

# -----------------------------------------------------------------------------
# 7. Example regression plot: evening safety perception and reported victimization
# -----------------------------------------------------------------------------

evening_safety_dependent <- "ams_data_2023_Sense.of.safety.in.the.evening..1.10."
reported_victimization_independent <- "ams_data_2023_Safety.index..reported.victimization.index"

example_plot_data <- clean_data %>%
  filter(
    !is.na(.data[[evening_safety_dependent]]),
    !is.na(.data[[reported_victimization_independent]])
  )

example_model <- lm(
  example_plot_data[[evening_safety_dependent]] ~
    example_plot_data[[reported_victimization_independent]]
)

print(summary(example_model))

example_plot <- ggplot(
  example_plot_data,
  aes(x = .data[[reported_victimization_independent]], y = .data[[evening_safety_dependent]])
) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(
    title = "Regression of Evening Safety Perception on Reported Victimization Index",
    x = reported_victimization_independent,
    y = evening_safety_dependent
  ) +
  theme_minimal()

print(example_plot)

ggsave(
  filename = "outputs/evening_safety_vs_reported_victimization.png",
  plot = example_plot,
  width = 8,
  height = 6
)
