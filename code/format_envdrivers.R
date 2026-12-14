#' Organize CHELSA data

rm(list = ls())

pacman::p_load(tidyverse,
               sf,
               terra,
               tidyterra,
               mapview)

# Visualize Bioclim data: Mean Monthly Precipitation of the Coldest Quarter
# (bio19)(1981 - 2010)
spr_bioclim <- rast("data_src/CHELSA_bio19_1981-2010_V.2.1.tif")

sf_wsd <- readRDS("data_fmt/sf_wsd.rds")

spr_bioclim <- crop(spr_bioclim, sf_wsd, mask = TRUE)

# already in pinpoint pixel analysis?
spr_wsd <- vect(sf_wsd)
mapview(spr_bioclim) +
  mapview(spr_wsd)




