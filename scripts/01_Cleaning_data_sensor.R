#####################################################################
# Script: 01_Cleaning_data_sensor
# Project: Thermal stability of termite mounds across vegetation
#          gradients in the Cerrado (Tamanduino)
#
# Kathleen Mahra, Kathleen Sena, Matheus Siebra, Sandro Pauli, Sofia Schirmer
#
# This script processes the temperature data collected in the field.
# Step 1: the raw sensor data are loaded and plotted.
# Step 2: the transient period (sensor installation) is removed using a
#         predefined cutoff time for each file.
# Step 3: the remaining data are resampled into 20-minute averages.
#
# The Tamanduino loggers write their column headers in Portuguese
# (Data, Hora, Solo_Bruto, Solo(%)). They are renamed to English
# (Date, Time, Soil_raw, Soil(%)) when the files are read, so every
# processed file uses English headers. The raw files are left untouched.
#
# Inputs:  data/raw/*.CSV
# Outputs: data/processed/cut_*.csv and data/processed/mean20_*.csv
#
# Run from the repository root.
#####################################################################

# Loading packages
library(tidyverse)
library(plotly)

# 1. Settings ---------------------------------------------------------
raw_dir       <- "data/raw"
processed_dir <- "data/processed"
dir.create(processed_dir, showWarnings = FALSE, recursive = TRUE)

# Translate the logger's Portuguese headers to English
header_map <- c(Date = "Data", Time = "Hora",
                Soil_raw = "Solo_Bruto", `Soil(%)` = "Solo(%)")

read_sensor <- function(path) {
  # All columns are read as text so the values are kept exactly as logged
  read_csv(path, col_types = cols(.default = col_character()),
           na = c("", "NA", "nan"),
           show_col_types = FALSE) %>%
    rename(any_of(header_map))
}

# Cutoff time for each file (end of the installation period)
cutoff_times <- c(
  "0713_P1_1CA_T1.CSV"  = "10:48:00",
  "0715_P8_3MA_T1.CSV"  = "11:30:00",
  "0716_P3_2CA.CSV"     = "10:35:00",
  "0716_P9_3CA.CSV"     = "11:07:00",
  "0717_P10_4CA_T2.CSV" = "12:18:00",
  "0717_P11_5CA_T1.CSV" = "12:22:00",
  "0718_P6_1MA_T2.CSV"  = "11:35:00",
  "0718_P7_2MA_T1.CSV"  = "12:15:00",
  "0721_P12_4MA_T1.CSV" = "12:30:00",
  "0721_P13_5MA_T2.CSV" = "09:25:00"
)

#########################################
# Step 1: Plot the raw data             #
#########################################

for (file_name in names(cutoff_times)) {
  file_path <- file.path(raw_dir, file_name)

  if (file.exists(file_path) && file.size(file_path) > 10) {
    df <- read_sensor(file_path) %>%
      mutate(DateTime = ymd_hms(paste(Date, Time)),
             T2 = as.numeric(`T2(C)`))

    p <- plot_ly(df, x = ~DateTime, y = ~T2, type = "scatter", mode = "lines",
                 name = "T2(C)") %>%
      layout(
        title = paste("Raw temperature: <b>", file_name, "</b>"),
        yaxis = list(title = "Temperature (°C)"),
        xaxis = list(title = "Time"),
        hovermode = "x unified"
      )
    print(p) # Shown in the RStudio Viewer
  } else {
    message("Warning: file ", file_name, " not found or empty.")
  }
}

#########################################
# Step 2: Remove transient data         #
#########################################

for (file_name in names(cutoff_times)) {
  cutoff_str <- cutoff_times[[file_name]]
  file_path  <- file.path(raw_dir, file_name)

  message("\nProcessing: ", file_name, " | Cutoff time: ", cutoff_str)

  if (!file.exists(file_path) || file.size(file_path) <= 10) {
    message("-> WARNING: file not found or empty. Skipped.")
    next
  }

  df <- read_sensor(file_path) %>%
    mutate(DateTime_tmp = ymd_hms(paste(Date, Time)))

  # Cutoff moment on the first day of the series
  first_day     <- as.Date(df$DateTime_tmp[!is.na(df$DateTime_tmp)][1])
  cutoff_moment <- ymd_hms(paste(first_day, cutoff_str))

  df_filtered <- df %>% filter(DateTime_tmp >= cutoff_moment)

  # Plot to check the cutoff
  p <- plot_ly(df_filtered, x = ~DateTime_tmp, y = ~as.numeric(`T2(C)`),
               type = "scatter", mode = "lines") %>%
    layout(title = paste("Cut series:", file_name))
  print(p)

  # Remove the temporary column and save
  df_filtered <- df_filtered %>% select(-DateTime_tmp)

  new_name <- paste0("cut_", sub("\\.CSV$", ".csv", file_name))
  write_csv(df_filtered, file.path(processed_dir, new_name), na = "")

  message("-> Saved as: ", new_name)
  message(sprintf("-> Original rows: %d | Kept: %d | Removed: %d",
                  nrow(df), nrow(df_filtered), nrow(df) - nrow(df_filtered)))
}
message("\nCutoff step completed!")

##################################################
# Step 3: Resampling (20-minute averages)        #
##################################################

cut_files <- list.files(processed_dir, pattern = "^cut_.*\\.csv$",
                        full.names = TRUE, ignore.case = TRUE)
acceptable_margin <- 20 # readings a window may lack and still count as complete

for (file_path in cut_files) {
  file_name <- basename(file_path)
  message("\nComputing averages for: ", file_name)

  # 1. Load the data
  df <- read_csv(file_path, show_col_types = FALSE)

  # 2. Build the date-time
  df <- df %>% mutate(DateTime = ymd_hms(paste(Date, Time)))

  # 3. Shift the time by -10 min and group into 20-minute windows
  df_mean <- df %>%
    mutate(DateTime_shifted = DateTime - minutes(10),
           Period = floor_date(DateTime_shifted, "20 mins")) %>%
    group_by(Period) %>%
    summarise(
      across(where(is.numeric), ~ mean(.x, na.rm = TRUE)),
      Count = n(),
      .groups = "drop"
    ) %>%
    filter(!is.na(Period))

  # 4. Drop incomplete windows at the start and end of the series
  if (nrow(df_mean) > 0) {
    max_size  <- max(df_mean$Count, na.rm = TRUE)
    min_limit <- max_size - acceptable_margin

    if (df_mean$Count[1] < min_limit) {
      df_mean <- df_mean[-1, ]
      message("-> First window discarded (incomplete).")
    }

    n_rows <- nrow(df_mean)
    if (n_rows > 0 && df_mean$Count[n_rows] < min_limit) {
      df_mean <- df_mean[-n_rows, ]
      message("-> Last window discarded (incomplete).")
    }
  }

  # 5. Restore the actual time (+20 min) and rebuild the Date and Time columns
  df_mean <- df_mean %>%
    mutate(DateTime_final = Period + minutes(20),
           Date = format(DateTime_final, "%Y/%m/%d"),
           Time = format(DateTime_final, "%H:%M:%S")) %>%
    mutate(across(where(is.numeric), ~ round(.x, 2)))

  # Plot to check the averages
  if (nrow(df_mean) > 0) {
    p <- plot_ly(df_mean, x = ~DateTime_final, y = ~`T2(C)`,
                 type = "scatter", mode = "lines+markers") %>%
      layout(title = paste("20-minute averages:", file_name))
    print(p)
  }

  # 6. Drop helper columns and order the columns for saving
  df_save <- df_mean %>%
    select(Date, Time, everything(), -Period, -Count, -DateTime_final)

  new_name <- paste0("mean20_", sub("^cut_", "", file_name))
  write_csv(df_save, file.path(processed_dir, new_name))

  message("-> Saved as: ", new_name, " | Number of averages: ", nrow(df_save))
}

message("\nProcessing completed!")
