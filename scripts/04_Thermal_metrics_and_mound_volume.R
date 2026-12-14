#####################################################################
# Script: 04_Thermal_metrics_and_mound_volume
# Project: Thermal stability of termite mounds across vegetation
#          gradients in the Cerrado (Tamanduino)
#
# Kathleen Mahra, Kathleen Sena, Matheus Siebra, Sandro Pauli, Sofia Schirmer
#
# This script quantifies thermal lag and thermal damping between the
# external temperature sensor (T1) and the sensor inside the termite
# mound (T2), estimates mound volume and builds the final dataset.
#
# Steps:
# 1. The sampling point, mound code and environment type are read from
#    each file name (e.g. "cut_0713_P1_1CA_T1.csv" -> P1, 1CA, Open).
# 2. Only the first day of valid data is kept for each sampling point.
# 3. Daily thermal amplitudes are calculated for T1 and T2, and the
#    damping ratio is computed as:
#
#        damping_ratio = amp_T2 / amp_T1   (internal / external)
#
#    Lower values mean the mound buffers external variation better.
# 4. The T1 peak is searched for during daytime (08:00-18:00) and the T2
#    peak within the 10 hours that follow it. Thermal lag is the time
#    between the two peaks, in minutes.
# 5. The absolute difference between the two peaks and the daily mean
#    absolute difference |T1 - T2| are calculated.
# 6. Mound volume is estimated as a semi-ellipsoid:
#
#        V = (2/3) * pi * a * b * c
#
#    where a = height, b = major semi-axis (major diameter / 2) and
#    c = minor semi-axis (minor diameter / 2). Measurements are in cm,
#    so V is in cm^3; it is divided by 1000 and reported in litres.
# 7. Thermal metrics are joined with the field data by mound_id and
#    saved as "outputs/final_data.csv".
#
# Main variables (see outputs/metadata.csv for the full dictionary):
# amp_T1, amp_T2:   daily thermal amplitude of T1 and T2 (°C)
# damping_ratio:    amp_T2 / amp_T1 (dimensionless)
# peak_time_T1/T2:  time of the T1 / T2 temperature peak
# max_temp_T1/T2:   peak temperature of T1 / T2 (°C)
# lag_minutes:      time between the T1 and T2 peaks (minutes)
# abs_delta_T_peak: |max T1 - max T2| (°C)
# abs_delta_T_mean: daily mean of |T1 - T2| (°C)
#
# Run from the repository root.
#####################################################################

# Loading packages
library(dplyr)
library(readr)
library(stringr)
library(lubridate)

# Input files: transient-free sensor series produced by script 01
cut_files <- list.files("data/processed", pattern = "^cut_.*\\.csv$",
                        full.names = TRUE)
sensor_data <- lapply(cut_files, read_csv, show_col_types = FALSE)

lag_table <- NULL
for (i in seq_along(sensor_data)) {

  df_raw <- sensor_data[[i]]
  file_name <- basename(cut_files[i])

  # Identifiers
  point_id   <- str_extract(file_name, "P[0-9]+")
  mound_code <- str_extract(file_name, "[0-9]*[MC]A[0-9]*")
  environment_type <- ifelse(str_detect(mound_code, "MA"), "Forest", "Open")
  full_id <- paste0(point_id, "_", mound_code)

  # Safety check: skip points that have already been processed
  if (full_id %in% lag_table$full_id) next

  # Validate columns
  if (!all(c("Date", "Time", "T1(C)", "T2(C)") %in% names(df_raw))) next

  # Parse date/time robustly and drop missing values
  df_proc <- df_raw %>%
    mutate(
      DateTime = parse_date_time(paste(Date, Time),
                                 orders = c("ymd HMS", "dmy HMS", "ymd HM", "dmy HM")),
      Day = as.Date(DateTime)
    ) %>%
    filter(!is.na(DateTime), !is.na(`T1(C)`), !is.na(`T2(C)`))

  if (nrow(df_proc) == 0) next

  # Keep strictly the first day
  first_day <- unique(df_proc$Day)[1]
  df_day <- df_proc %>% filter(Day == first_day)

  if (nrow(df_day) < 10) next

  # ------------------------------------------------------------------
  # Daily amplitude
  # ------------------------------------------------------------------
  amp_t1 <- max(df_day$`T1(C)`, na.rm = TRUE) - min(df_day$`T1(C)`, na.rm = TRUE)
  amp_t2 <- max(df_day$`T2(C)`, na.rm = TRUE) - min(df_day$`T2(C)`, na.rm = TRUE)

  # Dimensionless thermal damping ratio (amp_T2 / amp_T1)
  damping_ratio <- ifelse(amp_t1 > 0, amp_t2 / amp_t1, NA)

  # ------------------------------------------------------------------
  # Temperature peaks, thermal lag and absolute differences
  # ------------------------------------------------------------------

  # T1 peak (daytime window, 08:00 to 18:00)
  df_daytime <- df_day %>% filter(hour(DateTime) >= 8 & hour(DateTime) <= 18)
  if (nrow(df_daytime) == 0) df_daytime <- df_day

  idx_t1  <- which.max(df_daytime$`T1(C)`)
  time_t1 <- df_daytime$DateTime[idx_t1]
  max_t1  <- df_daytime$`T1(C)`[idx_t1]

  # T2 peak (window of up to 10 hours after the T1 peak)
  df_after_t1 <- df_day %>%
    filter(DateTime >= time_t1 & DateTime <= (time_t1 + hours(10)))

  if (nrow(df_after_t1) > 0) {
    idx_t2  <- which.max(df_after_t1$`T2(C)`)
    time_t2 <- df_after_t1$DateTime[idx_t2]
    max_t2  <- df_after_t1$`T2(C)`[idx_t2]

    lag_min <- as.numeric(difftime(time_t2, time_t1, units = "mins"))

    abs_delta_t_peak <- abs(max_t1 - max_t2)                            # |max T1 - max T2|
    abs_delta_t_mean <- mean(abs(df_day$`T1(C)` - df_day$`T2(C)`))      # daily mean |T1 - T2|

    if (lag_min >= 0) {
      lag_table <- bind_rows(
        lag_table,
        tibble(
          file = file_name,
          point = point_id,
          mound_code = mound_code,
          environment_type = environment_type,
          full_id = full_id,
          sensor_date = first_day,
          peak_time_T1 = time_t1,
          max_temp_T1 = max_t1,
          peak_time_T2 = time_t2,
          max_temp_T2 = max_t2,
          amp_T1 = round(amp_t1, 2),
          amp_T2 = round(amp_t2, 2),
          lag_minutes = round(lag_min, 2),
          damping_ratio = round(damping_ratio, 4),
          abs_delta_T_peak = round(abs_delta_t_peak, 2),
          abs_delta_T_mean = round(abs_delta_t_mean, 2)
        )
      )
    }
  }
}

# ------------------------------------------------------------------
# Mound volume (semi-ellipsoid), in litres
# ------------------------------------------------------------------
field_data <- read_csv("data/field/mound_field_data.csv", show_col_types = FALSE)

field_data <- field_data %>%
  mutate(mound_volume_L = (2/3) * pi *
           mound_height_cm *
           (maj_diameter_cm / 2) *
           (min_diameter_cm / 2) / 1000)

# Combine datasets
final_data <- field_data %>%
  left_join(lag_table, by = c("mound_id" = "mound_code"))

print(final_data)
dir.create("outputs", showWarnings = FALSE)
write_csv(final_data, "outputs/final_data.csv")
