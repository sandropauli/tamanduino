/*
 * Tamanduino: low-cost temperature and humidity data logger
 *
 * Firmware for the Arduino Uno data logger used in:
 * "Does canopy cover influence the thermal buffering capacity of termite
 *  mounds in a tropical savanna?"
 *
 * Copyright (c) 2026 Sandro Pauli, Kathleen Sena, Kathleen Mahra,
 * Matheus Siebra, Sofia C. Schirmer
 * Licensed under the MIT License (see LICENSE in the repository root).
 *
 * Every 5 seconds the logger reads all sensors and appends one line to a
 * CSV file on the microSD card. A new file, named MMDDHHMM.csv from the
 * real-time clock, is created each time the board is powered on.
 *
 * Wiring (see hardware/tamanduino_wiring_diagram.png):
 *   S1  DHT11, external sensor (T1, H1) ...... D2
 *   S2  DHT11, sensor inside the mound (T2, H2) D3
 *   S3  DHT22, additional sensor (T3, H3) ..... D7   (not used in the article)
 *   S4  soil moisture sensor, analog output ... A0   (not used in the article)
 *   DS3231 real-time clock (I2C) .............. SDA = A4, SCL = A5
 *   microSD card module (SPI) ................. CS = D10, MOSI = D11,
 *                                                MISO = D12, SCK = D13
 *
 * Required libraries: DHT sensor library (Adafruit), RTClib (Adafruit),
 * SD, SPI and Wire (included with the Arduino IDE).
 */

#include <Arduino.h>
#include "DHT.h"
#include <SD.h>
#include <SPI.h>
#include <Wire.h>
#include <RTClib.h>

// --- Sensor pins ---
#define DHTPIN_S1 2   // DATA pin of sensor S1 (DHT11, external)
#define DHTPIN_S2 3   // DATA pin of sensor S2 (DHT11, inside the mound)
#define DHTPIN_S3 7   // DATA pin of module S3 (DHT22)
#define SOIL_PIN A0   // Analog output (AO) of soil moisture sensor S4

// --- SD card settings ---
File logFile;
const int chipSelectPin = 10; // Chip Select (CS) pin of the SD card module

// --- Real-time clock (I2C bus) ---
RTC_DS3231 rtc;

// --- DHT sensor types ---
#define DHTTYPE_11 DHT11
#define DHTTYPE_22 DHT22

// --- DHT sensor objects ---
DHT dht_S1(DHTPIN_S1, DHTTYPE_11);
DHT dht_S2(DHTPIN_S2, DHTTYPE_11);
DHT dht_S3(DHTPIN_S3, DHTTYPE_22);

// --- Timing ---
const unsigned long LOG_INTERVAL = 5000ul; // Interval between readings (ms)
unsigned long lastLogTime = 0;
bool firstReading = true;

// --- Name of the log file, set at start-up ---
char fileName[13]; // 8.3 format (8 characters + dot + 3-character extension + null)

void setup() {
  Serial.begin(9600);
  Wire.begin();

  pinMode(chipSelectPin, OUTPUT);

  // Start the real-time clock
  if (!rtc.begin()) {
    Serial.println(F("RTC error!"));
    while (1);
  }

  // Set the clock to the date and time the sketch was compiled.
  // Uncomment the line below, upload the sketch ONCE to set the clock,
  // then comment it again and upload the sketch a second time. If it is
  // left active, the clock is reset to the compile time at every power-up.
  // rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));

  // Start the SD card
  Serial.print(F("SD card... "));
  if (SD.begin(chipSelectPin)) {
    Serial.println(F("OK."));
  } else {
    Serial.println(F("SD error. Check the connections."));
    return;
  }

  // --- Set the file name from the real-time clock ---
  // Every start-up creates a new file name within the 8.3 limit
  DateTime now = rtc.now();

  // Format: MMDDHHMM.csv (month, day, hour, minute)
  sprintf(fileName, "%02d%02d%02d%02d.csv", now.month(), now.day(), now.hour(), now.minute());

  Serial.print(F("Log file: "));
  Serial.println(fileName);

  // Create or open the file and write the header if the file is new
  logFile = SD.open(fileName, FILE_WRITE);
  if (logFile) {
    // A file of size 0 is new, so it needs the header
    if (logFile.size() == 0) {
      logFile.println(F("Date,Time,T1(C),H1(%),T2(C),H2(%),T3(C),H3(%),Soil_raw,Soil(%)"));
    }
    logFile.close();
  } else {
    Serial.println(F("Error creating or opening the CSV file!"));
  }

  // Start the DHT sensors
  dht_S1.begin();
  dht_S2.begin();
  dht_S3.begin();

  Serial.println(F("Logging started. Continuous mode."));
  Serial.println(F("------------------------------------------------------"));
}

void loop() {
  // Check whether LOG_INTERVAL has passed since the last reading
  if ((millis() - lastLogTime >= LOG_INTERVAL) || firstReading) {

    // Keep the interval accurate by advancing the schedule by a fixed step
    if (firstReading) {
      lastLogTime = millis();
      firstReading = false;
    } else {
      lastLogTime += LOG_INTERVAL;
    }

    // --- Sensor readings ---
    float h1 = dht_S1.readHumidity();
    float t1 = dht_S1.readTemperature();

    float h2 = dht_S2.readHumidity();
    float t2 = dht_S2.readTemperature();

    float h3 = dht_S3.readHumidity();
    float t3 = dht_S3.readTemperature();

    int soil_raw = analogRead(SOIL_PIN);
    int soil_percent = map(soil_raw, 1023, 0, 0, 100);

    DateTime now = rtc.now();

    // --- Serial monitor output ---
    Serial.print(now.year(), DEC); Serial.print('/');
    Serial.print(now.month(), DEC); Serial.print('/');
    Serial.print(now.day(), DEC); Serial.print(' ');
    Serial.print(now.hour(), DEC); Serial.print(':');
    Serial.print(now.minute(), DEC); Serial.print(':');
    Serial.print(now.second(), DEC); Serial.println();

    Serial.print(F("S1 -> T: ")); Serial.print(t1, 1); Serial.print(F(" C | H: ")); Serial.print(h1, 1); Serial.println(F(" %"));
    Serial.print(F("S2 -> T: ")); Serial.print(t2, 1); Serial.print(F(" C | H: ")); Serial.print(h2, 1); Serial.println(F(" %"));
    Serial.print(F("S3 -> T: ")); Serial.print(t3, 1); Serial.print(F(" C | H: ")); Serial.print(h3, 1); Serial.println(F(" %"));
    Serial.print(F("S4 -> Soil: ")); Serial.print(soil_raw); Serial.print(F(" | Soil(%): ")); Serial.print(soil_percent); Serial.println(F(" %"));

    // --- Write to the SD card ---
    logFile = SD.open(fileName, FILE_WRITE);

    if (logFile) {
      logFile.print(now.year(), DEC); logFile.print('/');
      logFile.print(now.month(), DEC); logFile.print('/');
      logFile.print(now.day(), DEC); logFile.print(',');
      logFile.print(now.hour(), DEC); logFile.print(':');
      logFile.print(now.minute(), DEC); logFile.print(':');
      logFile.print(now.second(), DEC); logFile.print(',');

      logFile.print(t1, 1); logFile.print(','); logFile.print(h1, 1); logFile.print(',');
      logFile.print(t2, 1); logFile.print(','); logFile.print(h2, 1); logFile.print(',');
      logFile.print(t3, 1); logFile.print(','); logFile.print(h3, 1); logFile.print(',');
      logFile.print(soil_raw); logFile.print(','); logFile.println(soil_percent);

      logFile.close();
      Serial.println(F(" -> Saved to SD."));
    } else {
      Serial.println(F(" -> Error writing to SD!"));
    }
    Serial.println(F("-----------------------------------"));
  }
}
