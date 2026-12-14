#####################################################################
# Script: 03_Microclimate_analysis
# Project: Thermal stability of termite mounds across vegetation
#          gradients in the Cerrado (Tamanduino)
#
# Kathleen Mahra, Kathleen Sena, Matheus Siebra, Sandro Pauli, Sofia Schirmer
# 
# This script aims to calculate microclimate temperature metrics
# from data collected using Tamanduino temperature sensors.
#
# First, the temperature difference between sensors T1 and T2 is calculated.
# Next, descriptive statistics are calculated for each temperature sensor,
# including mean, maximum, minimum, thermal amplitude, standard deviation,
# and coefficient of variation.
# The temperature difference between T1 and T2 is also summarized using
# the same descriptive metrics.
#
# The script processes all CSV files located in the specified folder.
# The sampling point is automatically identified from the file name
# using the pattern "P" followed by a number (e.g., P1, P2, P3).
#
# The final results are combined into a single data frame, rounded to
# three decimal places, and saved as "outputs/microclimate_metrics.csv".
#
# T1 is the external sensor and T2 the sensor inside the mound.
#
# Variable definitions:
# T1_mean: Mean temperature recorded by sensor T1.
# T1_max: Maximum temperature recorded by sensor T1.
# T1_min: Minimum temperature recorded by sensor T1.
# T1_thermal_amplitude: Difference between maximum and minimum T1 temperature.
# T1_SD: Standard deviation of temperature recorded by sensor T1.
# T1_CV: Coefficient of variation of T1 temperature (%).
#
# T2_mean: Mean temperature recorded by sensor T2.
# T2_max: Maximum temperature recorded by sensor T2.
# T2_min: Minimum temperature recorded by sensor T2.
# T2_thermal_amplitude: Difference between maximum and minimum T2 temperature.
# T2_SD: Standard deviation of temperature recorded by sensor T2.
# T2_CV: Coefficient of variation of T2 temperature (%).
#
# Delta_T1_T2: Temperature difference between T1 and T2 (T1 - T2).
# Delta_mean: Mean temperature difference between T1 and T2.
# Delta_max: Maximum temperature difference between T1 and T2.
# Delta_min: Minimum temperature difference between T1 and T2.
# Delta_amplitude: Difference between maximum and minimum Delta_T1_T2.
# Delta_SD: Standard deviation of the temperature difference.
# Delta_CV: Coefficient of variation of the temperature difference (%).
##################################
# Run from the repository root.
##################################
# Loading packages
library(dplyr)
library(lubridate)
library(stringr)

analyze_microclimate <- function(data){
  data <- data %>%
    mutate(
      Delta_T1_T2 = `T1(C)` - `T2(C)`
    )
  
  metrics <- data.frame(
    T1_mean = mean(data$`T1(C)`, na.rm = TRUE),
    T1_max = max(data$`T1(C)`, na.rm = TRUE),
    T1_min = min(data$`T1(C)`, na.rm = TRUE),
    T1_thermal_amplitude = diff(range(data$`T1(C)`, na.rm = TRUE)),
    T1_SD = sd(data$`T1(C)`, na.rm = TRUE),
    T1_CV = 100 * sd(data$`T1(C)`, na.rm = TRUE) /
      mean(data$`T1(C)`, na.rm = TRUE),
    T2_mean = mean(data$`T2(C)`, na.rm = TRUE),
    T2_max = max(data$`T2(C)`, na.rm = TRUE),
    T2_min = min(data$`T2(C)`, na.rm = TRUE),
    T2_thermal_amplitude = diff(range(data$`T2(C)`, na.rm = TRUE)),
    T2_SD = sd(data$`T2(C)`, na.rm = TRUE),
    T2_CV = 100 * sd(data$`T2(C)`, na.rm = TRUE) /
      mean(data$`T2(C)`, na.rm = TRUE),
    
    Delta_mean = mean(data$Delta_T1_T2, na.rm = TRUE),
    Delta_max = max(data$Delta_T1_T2, na.rm = TRUE),
    Delta_min = min(data$Delta_T1_T2, na.rm = TRUE),
    Delta_amplitude = diff(range(data$Delta_T1_T2, na.rm = TRUE)),
    Delta_SD = sd(data$Delta_T1_T2, na.rm = TRUE),
    Delta_CV = 100 * sd(data$Delta_T1_T2, na.rm = TRUE) /
      abs(mean(data$Delta_T1_T2, na.rm = TRUE))
    
  )
  
  return(metrics)
  
}

# Folder with the 20-minute averages produced by script 01


files <- list.files(
  path = "data/processed",
  pattern = "^mean20_.*\\.csv$",
  full.names = TRUE
)

final_result <- data.frame()

for(file in files){
  
  data <- read.csv(file, check.names = FALSE)
  metrics <- analyze_microclimate(data)
  name <- basename(file)
  
  # Sampling point identified from the file name
  point <- str_extract(name, "P\\d+")
  
  metrics$point <- point
  final_result <- bind_rows(final_result, metrics)
  
}

final_result <- final_result %>%
  select(point, everything())

final_result <- final_result %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))

write.csv(final_result,
          "outputs/microclimate_metrics.csv",
          row.names = FALSE)
