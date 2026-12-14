#####################################################################
# Script: 02_Canopy_and_understory_analysis
# Project: Thermal stability of termite mounds across vegetation
#          gradients in the Cerrado (Tamanduino)
#
# Kathleen Mahra, Kathleen Sena, Matheus Siebra, Sandro Pauli, Sofia Schirmer
#
# This script measures canopy and understory cover from photographs.
# First, image resolution is reduced to shorten processing time.
# Next, each image is converted to black and white pixels and cover is
# measured as the proportion of black pixels.
#
# Canopy images must be named P01_dos, P02_dos, P03_dos, and so on
# ("dos" = dossel, canopy). Understory images must be named P01_sub1,
# P01_sub2, P01_sub3, P01_sub4, P02_sub1, and so forth ("sub" =
# sub-bosque, understory). There are four understory photos per point;
# their mean gives the point's understory cover.
#
# The photographs are not included in this repository. Set the folder
# paths below to where the images are stored on your computer.
#####################################################################

# Loading packages
library(bwimage)
library(magick)

# Folders with the original photographs (edit these paths)
understory_dir <- "path/to/understory_photos"
canopy_dir     <- "path/to/canopy_photos"

# Reduce image resolution and save copies in <folder>/reduced_img
reduce_images <- function(folder, width = "500") {
  out_dir <- file.path(folder, "reduced_img")
  if (!dir.exists(out_dir)) dir.create(out_dir)

  files <- list.files(folder, pattern = "\\.(jpe?g|png|tiff?)$",
                      ignore.case = TRUE, full.names = TRUE)
  for (f in files) {
    img <- image_resize(image_read(f), width)
    image_write(img, path = file.path(out_dir, basename(f)))
  }
  out_dir
}

# Convert one image to black/white, plot it and return the matrix
image_processing <- function(file, channel = "b") {
  img <- threshold_color(filename = file, channel = channel)
  image(t(img)[, nrow(img):1], col = c("white", "black"),
        xaxt = "n", yaxt = "n")
  img
}

# Proportion of black pixels in each image of a folder
measure_cover <- function(folder, channel = "b") {
  files <- list.files(folder, pattern = "\\.(jpe?g|png|tiff?)$",
                      ignore.case = TRUE, full.names = TRUE)
  images <- lapply(files, image_processing, channel = channel)
  sapply(images, denseness_total)
}

#### Understory ####

reduced_understory <- reduce_images(understory_dir)
understory_values  <- measure_cover(reduced_understory)

# Mean of the four photos taken at each point
understory_mean <- tapply(understory_values,
                          ceiling(seq_along(understory_values) / 4), mean)

understory_data <- data.frame(
  point = paste0("P", seq_along(understory_mean)),
  understory_cover = as.numeric(understory_mean)
)
write.csv(understory_data, "understory_cover.csv", row.names = FALSE)

#### Canopy ####

reduced_canopy <- reduce_images(canopy_dir)
canopy_values  <- measure_cover(reduced_canopy)

canopy_data <- data.frame(
  point = paste0("P", seq_along(canopy_values)),
  canopy_cover = as.numeric(canopy_values)
)
write.csv(canopy_data, "canopy_cover.csv", row.names = FALSE)

print(understory_data)
print(canopy_data)
