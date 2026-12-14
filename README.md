# Tamanduino

**Thermal stability of termite mounds across vegetation gradients in the Cerrado, using open-source hardware to answer ecological questions**

Field Course of the Quantitative Ecology Training Program (Programa de Formação em Ecologia Quantitativa), Instituto Serrapilheira

**Site:** Chapada dos Veadeiros, Cavalcante, Goiás, Brazil
**Authors:** Kathleen Mahra, Kathleen Sena, Matheus Siebra, Sandro Pauli, Sofia Schirmer
**Year:** 2026

> This repository is the English version of
> [Programa-de-Formacao-2026-Projeto-Termorregulacao-em-Cupinzeiros](https://github.com/sandropauli/Programa-de-Formacao-2026-Projeto-Termorregulacao-em-Cupinzeiros).
> See [Changes from the original repository](#changes-from-the-original-repository) below.

---

## Description

Termite mounds act as thermal insulators, keeping a homeostatic environment, in terms of temperature and humidity, for termites and their associated organisms (Ndlovu et al., 2021). However, the internal thermal stability of a mound depends both on its architecture and on external environmental factors, such as the thermal amplitude of the environment and vegetation cover (Ndlovu & Pérez-Rodríguez, 2018; Ndlovu et al., 2021).

This project analyses the thermal stability of Cerrado termite mounds by comparing the daily variation of air and soil-surface temperature and humidity with the variation inside the mound. We investigated how the thermal stability of mounds in two Cerrado vegetation types (open field and riparian forest) relates to the complexity of the surrounding vegetation, and how it relates to mound volume.

Our initial questions were:

1. How does vegetation structure affect the microclimate inside Cerrado termite mounds?
2. How does mound volume affect the microclimate inside Cerrado termite mounds?

Based on previous studies, we expected that:

1. Mounds in areas with more complex vegetation have lower daily thermal variation, because open environments tend to have larger thermal amplitudes than closed ones.
2. Larger mounds are better thermal insulators (they lose and gain heat more slowly) than smaller ones, because larger bodies have a lower surface-to-volume ratio and therefore less surface for heat exchange.

## Objective

To investigate how environmental and structural factors (canopy complexity, understory complexity and mound volume) influence the variation of the internal temperature of Cerrado termite mounds relative to the external temperature.

## Data collection and processing

### Sensors

We sampled 5 termite mounds in a transitional open grassland (*campo limpo*) area at Fazenda Miraflores and 5 mounds in a riparian forest (*mata ciliar*) at RPPN Vale das Araras. Using sensors we built ourselves (the **Tamanduino**), we recorded temperature and humidity inside and outside the mounds over six days.

Two systems based on an Arduino UNO were built. Each one has:

- three temperature and humidity sensors (DHT-11): one in the air, one on the soil surface and one inside the mound;
- one soil moisture sensor (HW-080);
- one real-time clock (RTC DS1307);
- one SD card reader module.

The sensors were programmed to record temperature and humidity every 5 seconds, although the actual interval varied. On average, 269,440.9 ± 159,949.4 (mean ± SD) readings were recorded per sampling day. The data were then processed to remove readings from the installation and removal of the sensors, and averaged in 20-minute windows, giving 65 ± 4.8 averages per mound.

The logger columns are:

| Column | Description |
| --- | --- |
| `Date`, `Time` | Date and time from the real-time clock |
| `T1(C)`, `H1(%)` | External sensor: temperature (°C) and relative humidity (%) |
| `T2(C)`, `H2(%)` | Sensor inside the mound: temperature (°C) and relative humidity (%) |
| `T3(C)`, `H3(%)` | Third external DHT-11 sensor: temperature (°C) and relative humidity (%) |
| `Soil_raw` | Raw reading of the soil moisture sensor |
| `Soil(%)` | Soil moisture (%) |

The raw files in `data/raw/` are kept exactly as written by the loggers, so their headers are in Portuguese (`Data`, `Hora`, `Solo_Bruto`, `Solo(%)`). Script 01 translates them to the English names above when it reads them.

### Thermal metrics

To assess the thermal stability of the mounds, we calculated two metrics:

- **ΔT**: the absolute difference between external and internal temperature, |T<sub>ext</sub> − T<sub>int</sub>|, averaged over the day.
- **Damping ratio**: the ratio between the internal and external daily thermal amplitudes, A<sub>int</sub> / A<sub>ext</sub>, where A = T<sub>max</sub> − T<sub>min</sub>. The lower the damping ratio, the better the mound insulates against external variation.

We also recorded the thermal lag: the time between the external temperature peak and the internal temperature peak.

### Mound volume

For every mound we measured height (cm), largest, mean and smallest circumference (cm), and major and minor diameter (cm). Volume was calculated from height and the two diameters with the semi-ellipsoid formula:

V = (2/3) · π · a · b · c

where *a* is the height, *b* is the major semi-axis (major diameter / 2) and *c* is the minor semi-axis (minor diameter / 2). Because the measurements are in cm, V is in cm³; it is divided by 1000 and reported in litres.

We also collected soldier and worker termites from each mound for identification to family level.

### Vegetation complexity

At each mound we took four photographs of the canopy and of the understory (the understory against a white cloth). Image resolution was reduced to speed up processing, and the images were converted to black and white pixels. Canopy and understory cover at each mound is the mean proportion of black pixels in its photographs.

### Sensor validation

The temperature and humidity sensors were validated against a commercial sensor (Kestrel 5000), with simultaneous readings every 10 minutes. The soil moisture sensor was calibrated with soil and water collected in each vegetation type: 10 mL of water was added to every 150 g of soil and moisture was recorded repeatedly until the soil was saturated. This was done separately for each vegetation type.

### Statistical analysis

Beta regression was used to test the relationship between the damping ratio and canopy cover, understory cover and mound volume, with the damping ratio as the response and each of the other variables as the predictor. The relationships between ΔT and canopy cover, understory cover and mound volume were tested with linear regression, with ΔT as the response.

## Results

The termites collected from the sampled mounds belong to two subfamilies: Nasutitermitinae and Syntermitinae. In the open field we only collected Nasutitermitinae, while in the forest we collected both subfamilies.

The sensor data show lower daily variation in internal temperature than in external temperature in mounds of both areas. Daily variation in humidity is also lower inside the mounds of both areas, with high humidity during the day. Temperatures, both outside and inside the mounds, were lower in the forest than in the open field, while humidity was higher.

There was no significant relationship between the thermal damping ratio and vegetation complexity (canopy cover: pseudo-R² = 0.086, p = 0.312; understory cover: pseudo-R² = 0.085, p = 0.356), or between the damping ratio and mound volume (pseudo-R² = 0.098, p = 0.333). Although the effect is weak, open-field mounds had lower damping ratios, suggesting they may be better at keeping their internal temperature stable. Mounds in both areas had similar volumes.

There was also no significant relationship between the daily mean |ΔT| and vegetation complexity (canopy cover: R² = 0.187, p = 0.211; understory cover: R² = 0.002, p = 0.903), or between the daily mean |ΔT| and mound volume (R² = 0.003, p = 0.889). Open-field mounds with lower canopy cover showed larger differences between internal and external temperature. The effects of understory cover and of mound volume on the daily mean |ΔT| are very small.

## Repository structure

```
tamanduino/
├── data/
│   ├── raw/          Raw sensor files, as written by the loggers
│   ├── processed/    cut_*: series without the installation period
│   │                 mean20_*: 20-minute averages
│   └── field/        mound_field_data.csv: field measurements of each mound
├── figures/
│   ├── Fig1_Damping_vs_Cover.png           Beta regressions
│   ├── Fig2_Mean_Abs_DeltaT_vs_Cover.png   Linear regressions
│   └── Fig3_Mound_Volume_Effect.png        Beta and linear regressions
├── outputs/
│   ├── final_data.csv              Final dataset (one row per mound)
│   ├── metadata.csv                Description of every variable in final_data.csv
│   └── microclimate_metrics.csv    Descriptive temperature statistics per point
├── scripts/
│   ├── 01_Cleaning_data_sensor.R
│   ├── 02_Canopy_and_understory_analysis.R
│   ├── 03_Microclimate_analysis.R
│   ├── 04_Thermal_metrics_and_mound_volume.R
│   └── 05_Statistical_analysis.R
└── README.md
```

File names give the month and day, the sampling point, the mound and the logger, e.g. `0713_P1_1CA_T1.CSV` = 13 July, point P1, mound 1CA, logger T1. In mound codes, **CA** stands for *campo aberto* (open field) and **MA** for *mata* (riparian forest).

## How to reproduce

Run the scripts in numerical order **from the repository root** (in RStudio, open the folder as a project or set it as the working directory). All paths are relative to the repository root.

| Script | Input | Output |
| --- | --- | --- |
| 01 | `data/raw/` | `data/processed/cut_*.csv`, `data/processed/mean20_*.csv` |
| 02 | Canopy and understory photographs (not included; set the folder paths at the top of the script) | `canopy_cover.csv`, `understory_cover.csv` |
| 03 | `data/processed/mean20_*.csv` | `outputs/microclimate_metrics.csv` |
| 04 | `data/processed/cut_*.csv`, `data/field/mound_field_data.csv` | `outputs/final_data.csv` |
| 05 | `outputs/final_data.csv` | `figures/*.png` |

R packages used: `tidyverse` (`dplyr`, `readr`, `stringr`, `lubridate`, `ggplot2`), `plotly`, `bwimage`, `magick`, `ggrepel`, `patchwork` and `betareg`.

> **Note:** the raw file `data/raw/0713_P1_1CA_T1.CSV` was empty in the original repository, so script 01 cannot rebuild `cut_0713_P1_1CA_T1.csv` from it. The processed files for P1 are kept as they were.

## Final dataset

`outputs/final_data.csv` is a single wide table with one row per termite mound: 10 mounds, 5 per vegetation type. Each row combines three groups of variables:

1. **Identification:** `mound_id`, `date`, `sampling_day`, `vegetation_type`, `file`, `point`, `environment_type`, `full_id`, `sensor_date`
2. **Field measurements:**
   - morphometry: `mound_height_cm`, `maj_diameter_cm`, `min_diameter_cm`, `mound_volume_L`
   - vegetation complexity: `canopy_cover`, `understory_cover`
3. **Thermal stability metrics:**
   - temperature peaks: `peak_time_T1`, `max_temp_T1`, `peak_time_T2`, `max_temp_T2`
   - thermal amplitude: `amp_T1`, `amp_T2`
   - stability metrics: `lag_minutes`, `damping_ratio`, `abs_delta_T_peak`, `abs_delta_T_mean`

T1 is the external sensor and T2 is the sensor inside the mound. The full description, units and examples of every variable are in `outputs/metadata.csv`. The final table does not contain the raw or processed sensor readings, only the metrics calculated from them.

## Changes from the original repository

- Everything was translated into English: README, metadata, script comments, variable and column names, factor levels and figure labels. The raw sensor files were kept untouched.
- Four processed files (`cut_0717_P10_4CA_T2.csv`, `cut_0717_P11_5CA_T1.csv`, `cut_0718_P6_1MA_T2.csv` and `cut_0718_P7_2MA_T1.csv`) were empty in the original repository. They were rebuilt from the raw data with script 01. Script 01 reproduces the other processed files exactly, and script 04 reproduces the original thermal metrics of all 10 mounds exactly.
- The sampling dates of mounds 2CA and 5MA were corrected from 2027 to 2026.
- The README equations for ΔT, the damping ratio and mound volume, which were missing, were added.
- The description of the sensors was corrected: T1 is the external sensor and T2 is the sensor inside the mound (the original variable table had them swapped). This follows from the data: T2 has the smaller amplitude, ~95% humidity and peaks hours after T1.
- `mound_volume_L` is documented in litres, matching the values in the table and the figure axes. Script 04 now divides by 1000.
- The metadata example for the damping ratio was corrected (0.1326, not 1.326), and canopy and understory cover are described as measured from photographs.
- Scripts now use paths relative to the repository root and run end to end. Script 04 loads its own packages and data. Script 02's call `canopy_cover()(...)` was fixed.
- Field measurements of each mound were placed in `data/field/mound_field_data.csv` so script 04 can rebuild the final dataset.
- The article number of Ndlovu et al. (2021) was corrected to 103068.
- Figures were regenerated with English labels. The statistical results are identical to the original ones.

## References

Ndlovu, M., & Pérez-Rodríguez, A. (2018). Temperature fluctuations inside savanna termite mounds: Do size and plant shade matter? *Journal of Thermal Biology*, 74, 23–28.

Ndlovu, M., Nampa, G., Joseph, G. S., & Seymour, C. L. (2021). Plant shade enhances thermoregulation of internal environments in *Trinervitermes trinervoides* mounds. *Journal of Thermal Biology*, 100, 103068. https://doi.org/10.1016/j.jtherbio.2021.103068
