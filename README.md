# Tamanduino

**Does canopy cover influence the thermal buffering capacity of termite mounds in a tropical savanna?**

Data and analysis scripts for the article above, developed during the *Curso de Campo 2026* of the *Programa de Formação em Ecologia Quantitativa*, Instituto Serrapilheira.

**Study sites:** Miraflores Farm and Vale das Araras Private Natural Heritage Reserve (RPPN Vale das Araras), Cavalcante, Goiás, Brazil
**Authors:** Sandro Pauli, Kathleen Sena, Kathleen Mahra, Matheus Siebra, Arleu B. Viana-Jr, Caio Mattos, André M. Chagas, Sofia C. Schirmer
**Year:** 2026

---

## Description

Termite mounds can provide thermally buffered microhabitats that protect colonies from fluctuations in environmental temperature. However, the relative contributions of the surrounding vegetation and of mound characteristics to this buffering are poorly understood in Neotropical savannas.

We developed and validated a low-cost, Arduino-based temperature monitoring system (the **Tamanduino**, a name inspired by *tamanduá*, Portuguese for anteater) and used it to investigate how vegetation cover and mound volume relate to the thermal buffering of termite mounds in the Brazilian Cerrado. During the dry season (July 2026), we monitored internal and external temperatures simultaneously in ten termite mounds: five in open cerrado (*campo sujo*) at Miraflores Farm and five in gallery forest at RPPN Vale das Araras.

We predicted that:

1. Mounds in forested habitats would experience lower thermal variability than mounds in open habitats, because greater vegetation cover reduces exposure to solar radiation and buffers near-ground temperature fluctuations.
2. Larger mounds would experience lower thermal variability than smaller ones, because larger bodies have a lower surface-area-to-volume ratio and therefore exchange heat more slowly.

The study was conducted under ICMBio licence no. 106679-2.

## Methods

### Sensors (Tamanduino)

Two autonomous data loggers (Tamanduino 1 and Tamanduino 2) were built on the open-source Arduino Uno platform (ATmega328P microcontroller). Each one has:

- two DHT11 temperature and relative humidity sensors (ASAIR): one inside the mound (T2, H2) and one outside (T1, H1);
- one real-time clock module (DS3231) for timestamping;
- one microSD card module for data storage;
- a 5,000 mAh power bank.

The internal sensor was inserted through a rigid PVC tube about 15 cm deep into the mound wall. The external sensor was mounted on a vertical rod 32 cm above the ground, inside a ventilated radiation shield. The control unit was kept in a plastic container placed inside a cardboard radiation shield. The components and costs of one logger (USD 56.00 to 89.40, including the two 10 kΩ pull-up resistors) are listed in `hardware/bill_of_materials.csv` and in Table S1 of the article.

The loggers were cross-validated against a certified reference weather station (Kestrel 5000 Environmental Meter). For air temperature, Tamanduino 1 had an RMSE of 1.04 °C and a bias of −0.01 °C (56 paired observations), and Tamanduino 2 had an RMSE of 0.30 °C and a bias of −0.04 °C (30 paired observations). These deviations are within the nominal error of the DHT11 (±2 °C). Humidity data were not used in the analyses, because the humidity readings of the custom-built sensors did not correlate with those of the reference station.

The logger files contain the following columns:

| Column | Description |
| --- | --- |
| `Date`, `Time` | Date and time from the real-time clock |
| `T1(C)`, `H1(%)` | External sensor: temperature (°C) and relative humidity (%) |
| `T2(C)`, `H2(%)` | Sensor inside the mound: temperature (°C) and relative humidity (%) |
| `T3(C)`, `H3(%)`, `Soil_raw`, `Soil(%)` | Additional channels recorded by the loggers; not used in the article |

The raw files in `data/raw/` are kept exactly as written by the loggers, so their headers are in Portuguese (`Data`, `Hora`, `Solo_Bruto`, `Solo(%)`). Script 01 translates them to the English names above when it reads them.

### Field sampling

The two loggers were deployed at two mounds at a time and recorded continuously for one day. On the following day they were removed, the data were retrieved from the SD cards, and the loggers were deployed at two new mounds. Sampling lasted six days in total.

For each mound we measured height (*H*), major diameter (*D*<sub>major</sub>) and minor diameter (*D*<sub>minor</sub>). Volume was estimated assuming a semi-ellipsoidal shape:

V = (2/3) · π · *H* · (*D*<sub>major</sub> / 2) · (*D*<sub>minor</sub> / 2)

Because the measurements are in cm, V is in cm³. In this repository it is divided by 1000 and reported in litres (`mound_volume_L`). Termites collected from each mound were identified to subfamily level under a stereomicroscope.

### Vegetation cover

Vegetation cover was measured from smartphone photographs (Motorola Moto G75). Canopy cover comes from one photograph taken above each mound. Understory cover is the mean of four photographs taken at different points within 1 m of the mound, against a 1 m × 1 m white cloth. Images were standardized in resolution and thresholded on the blue channel with the `bwimage` (v. 1.3) and `magick` (v. 2.9.1) packages. Cover is the proportion of pixels classified as vegetation.

### Thermal data processing and metrics

For each series, the transient period at the start (sensor installation) was removed with a predefined cutoff time, and the data were averaged into 20-minute intervals rounded to two decimal places. Intervals at the start and end of a series with substantially fewer readings than the maximum were discarded. For each mound, the first day with valid records was used.

Five thermal buffering metrics were calculated for each mound (Table S2 of the article). A<sub>T1</sub> and A<sub>T2</sub> are the daily thermal amplitudes (T<sub>max</sub> − T<sub>min</sub>) of the external and internal sensors.

| Metric | Formula | Column in `final_data.csv` | Interpretation |
| --- | --- | --- | --- |
| Thermal damping ratio | A<sub>T2</sub> / A<sub>T1</sub> | `damping_ratio` | Lower values = stronger attenuation of external variation |
| Mean absolute temperature difference, \|ΔT\| (°C) | mean(\|T1 − T2\|) over the day | `abs_delta_T_mean` | Larger values = greater average separation between outside and inside |
| Thermal amplitude attenuation (°C) | A<sub>T1</sub> − A<sub>T2</sub> | `amp_T1 - amp_T2` | Larger values = greater reduction of daily fluctuation inside the mound |
| Absolute peak temperature difference (°C) | \|T1<sub>max</sub> − T2<sub>max</sub>\| | `abs_delta_T_peak` | Larger values = greater difference between outside and inside peaks |
| Thermal lag (min) | time of T2 peak − time of T1 peak | `lag_minutes` | Larger values = longer delay of the internal response |

The external peak is the maximum of T1 between 08:00 and 18:00, and the internal peak is the maximum of T2 within the following 10 hours.

### Statistical analysis

Canopy cover, understory cover and mound volume were the explanatory variables, and the five thermal metrics were the response variables, each in a separate model. The thermal damping ratio was analysed with beta regression, because it is bounded between 0 and 1. The other metrics were analysed with linear regression.

For the damping ratio and |ΔT|, models with canopy or understory cover alone were compared, using AIC, with models that added vegetation type as an additive effect or as an interaction. Influential observations were assessed with Cook's distance. For the damping-ratio models, a sensitivity analysis refitted the models without the observation with the largest Cook's distance. All analyses were run in R 4.5.1.

## Results

The Tamanduino loggers agreed well with the reference station (see *Sensors* above).

Mounds in both vegetation types kept relatively stable internal temperatures despite large external fluctuations: outside temperatures reached about 40 °C during the day and fell to about 11 °C at night. Temperatures were higher in open cerrado. Termites from open cerrado mounds belonged only to Nasutitermitinae, whereas gallery forest mounds had both Nasutitermitinae and Syntermitinae.

Mean ± SD for each vegetation type:

| Variable | Open cerrado | Gallery forest |
| --- | --- | --- |
| Mound height (cm) | 60.40 ± 10.06 | 66.40 ± 23.38 |
| Major diameter (cm) | 118.80 ± 36.09 | 122.80 ± 45.43 |
| Minor diameter (cm) | 88.40 ± 25.40 | 110.20 ± 42.88 |
| Mound volume (L) | 371.94 ± 293.53 | 620.49 ± 761.45 |
| Canopy cover (%) | 14.20 ± 20.57 | 73.20 ± 21.60 |
| Understory cover (%) | 19.80 ± 24.84 | 27.20 ± 22.16 |
| Thermal damping ratio | 0.15 ± 0.06 | 0.16 ± 0.05 |
| Mean absolute temperature difference (°C) | 7.63 ± 2.73 | 5.47 ± 1.45 |
| Thermal amplitude attenuation (°C) | 23.12 ± 3.16 | 13.66 ± 5.40 |
| Absolute peak temperature difference (°C) | 16.66 ± 3.60 | 8.82 ± 6.73 |
| Thermal lag (min) | 290.53 ± 136.95 | 315.90 ± 178.68 |

Associations between the thermal metrics and the explanatory variables (significant results in bold):

| Response | Predictor | β ± SE | p | R² / pseudo-R² |
| --- | --- | --- | --- | --- |
| Thermal damping ratio | Canopy cover | 0.003 ± 0.003 | 0.312 | 0.086 |
| Thermal damping ratio | Understory cover | 0.005 ± 0.005 | 0.356 | 0.085 |
| Thermal damping ratio | Mound volume | −0.000 ± 0.000 | 0.333 | 0.098 |
| Mean absolute temperature difference | Canopy cover | −0.028 ± 0.020 | 0.211 | 0.187 |
| Mean absolute temperature difference | Understory cover | 0.005 ± 0.037 | 0.903 | 0.002 |
| Mean absolute temperature difference | Mound volume | −0.000 ± 0.001 | 0.889 | 0.003 |
| **Thermal amplitude attenuation** | **Canopy cover** | **−0.157 ± 0.028** | **< 0.001** | **0.799** |
| Thermal amplitude attenuation | Understory cover | −0.126 ± 0.092 | 0.207 | 0.191 |
| Thermal amplitude attenuation | Mound volume | −0.001 ± 0.004 | 0.861 | 0.004 |
| **Absolute peak temperature difference** | **Canopy cover** | **−0.154 ± 0.031** | **0.001** | **0.757** |
| Absolute peak temperature difference | Understory cover | −0.179 ± 0.081 | 0.058 | 0.379 |
| Absolute peak temperature difference | Mound volume | 0.000 ± 0.004 | 0.980 | 0.000 |
| Thermal lag | Canopy cover | 1.534 ± 1.337 | 0.284 | 0.141 |
| **Thermal lag** | **Understory cover** | **4.235 ± 1.829** | **0.049** | **0.401** |
| Thermal lag | Mound volume | −0.122 ± 0.085 | 0.188 | 0.206 |

Volume coefficients are per litre.

- **Damping ratio and |ΔT|:** neither canopy nor understory cover was significantly associated with them, and adding vegetation type did not improve the models. The damping-ratio models were sensitive to one influential mound (4CA: 0% canopy cover, 4% understory cover, damping ratio 0.249). Without it, the damping ratio was positively associated with canopy cover (β = 0.0068 ± 0.0023, p = 0.003) and with understory cover (β = 0.0081 ± 0.0040, p = 0.043).
- **Canopy cover:** greater canopy cover was associated with smaller thermal amplitude attenuation and smaller absolute peak temperature differences.
- **Understory cover:** greater understory cover was associated with longer thermal lag.
- **Mound volume:** it was not significantly associated with any thermal metric.

## Repository structure

```
tamanduino/
├── data/
│   ├── raw/          Raw sensor files, as written by the loggers
│   ├── processed/    cut_*: series without the installation period
│   │                 mean20_*: 20-minute averages
│   └── field/        mound_field_data.csv: field measurements of each mound
├── figures/
│   ├── Fig1_Damping_vs_Cover.png           Damping ratio vs. canopy and understory cover
│   ├── Fig2_Mean_Abs_DeltaT_vs_Cover.png   |ΔT| vs. canopy and understory cover
│   └── Fig3_Mound_Volume_Effect.png        Damping ratio and |ΔT| vs. mound volume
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
├── hardware/
│   ├── tamanduino/
│   │   └── tamanduino.ino               Arduino firmware of the data logger
│   ├── tamanduino.fzz                   Fritzing project of the wiring diagram
│   ├── tamanduino_wiring_diagram.png    Wiring diagram
│   └── bill_of_materials.csv            Components and costs of one logger
├── LICENSE              MIT licence (code)
├── LICENSE-DATA         CC BY 4.0 licence (data, figures, documentation)
├── LICENSE-HARDWARE     CERN-OHL-P v2 licence (hardware design)
└── README.md
```

File names give the month and day, the sampling point, the mound and the logger, e.g. `0713_P1_1CA_T1.CSV` = 13 July, point P1, mound 1CA, logger T1. In mound codes, **CA** stands for *campo aberto* (open cerrado) and **MA** for *mata* (gallery forest). In the data files, the vegetation types are coded as `Open_cerrado` and `Gallery_forest`.

## How to reproduce

> Scripts 01 to 05 reproduce the data processing, the thermal metrics and the damping-ratio and |ΔT| models (Figures in `figures/`). The models for thermal amplitude attenuation, absolute peak temperature difference and thermal lag, the AIC comparisons, Cook's distance and the sensitivity analysis reported in the article can all be computed from `outputs/final_data.csv`, but they are not yet in the scripts.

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

T1 is the external sensor and T2 is the sensor inside the mound. Thermal amplitude attenuation is not stored as a column; it is `amp_T1 - amp_T2`. The full description, units and examples of every variable are in `outputs/metadata.csv`. The final table does not contain the raw or processed sensor readings, only the metrics calculated from them.


## Hardware

The `hardware/` folder contains everything needed to build a Tamanduino data logger:

- `tamanduino/tamanduino.ino`: Arduino firmware. Every 5 seconds it reads the sensors and appends one line to a CSV file on the microSD card. A new file, named `MMDDHHMM.csv` from the real-time clock, is created at each power-up.
- `tamanduino_wiring_diagram.png` and `tamanduino.fzz`: wiring diagram and its Fritzing project.
- `bill_of_materials.csv`: components, quantities and estimated costs of one logger.

Pin connections:

| Component | Arduino Uno pins |
| --- | --- |
| DHT11 S1, external sensor (T1, H1) | DATA → D2 (10 kΩ pull-up to 5 V) |
| DHT11 S2, sensor inside the mound (T2, H2) | DATA → D3 (10 kΩ pull-up to 5 V) |
| DS3231 real-time clock (ZS-042, I2C) | SDA → A4, SCL → A5 |
| microSD card module (SPI) | CS → D10, MOSI → D11, MISO → D12, SCK → D13 |
| Power bank | USB port |

All modules are powered from the Arduino 5 V and GND pins. The firmware also reads a DHT22 sensor (D7) and a soil moisture sensor (A0), which were connected to the loggers in the field but not used in the article (columns `T3(C)`, `H3(%)`, `Soil_raw` and `Soil(%)`).

To upload the firmware:

1. Install the Arduino IDE and the libraries *DHT sensor library* and *RTClib* (both by Adafruit) from the Library Manager.
2. Open `hardware/tamanduino/tamanduino.ino`.
3. Set the clock: uncomment the `rtc.adjust(...)` line, upload the sketch once, then comment the line again and upload the sketch a second time. If the line stays active, the clock is reset to the compile time at every power-up.

## License

This repository uses three licences:

| Content | Licence | File |
| --- | --- | --- |
| Code: R scripts in `scripts/` and the Arduino firmware | [MIT](https://opensource.org/licenses/MIT) | [`LICENSE`](LICENSE) |
| Data, figures and documentation: `data/`, `outputs/`, `figures/` and this README | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | [`LICENSE-DATA`](LICENSE-DATA) |
| Hardware design of the Tamanduino data logger | [CERN-OHL-P v2](https://ohwr.org/cern_ohl_p_v2.txt) | [`LICENSE-HARDWARE`](LICENSE-HARDWARE) |

## Citation

If you use these data or scripts, please cite the article: Pauli, S., Sena, K., Mahra, K., Siebra, M., Viana-Jr, A. B., Mattos, C., Chagas, A. M., & Schirmer, S. C. Does canopy cover influence the thermal buffering capacity of termite mounds in a tropical savanna? (in preparation).

## References

Ndlovu, M., & Pérez-Rodríguez, A. (2018). Temperature fluctuations inside savanna termite mounds: Do size and plant shade matter? *Journal of Thermal Biology*, 74, 23–28.

Ndlovu, M., Nampa, G., Joseph, G. S., & Seymour, C. L. (2021). Plant shade enhances thermoregulation of internal environments in *Trinervitermes trinervoides* mounds. *Journal of Thermal Biology*, 100, 103068. https://doi.org/10.1016/j.jtherbio.2021.103068
