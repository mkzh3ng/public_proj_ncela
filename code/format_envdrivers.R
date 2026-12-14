#' Organize CHELSA data

rm(list = ls())

pacman::p_load(tidyverse,
               sf,
               terra,
               tidyterra,
               mapview,
               exactextractr)

# Visualize Bioclim data: Mean Monthly Precipitation of the Coldest Quarter
# (bio19)(1981 - 2010)
spr_bioclim <- rast("data_src/CHELSA_bio19_1981-2010_V.2.1.tif")

sf_wsd <- readRDS("data_fmt/sf_wsd.rds")

spr_bioclim <- crop(spr_bioclim, sf_wsd, mask = TRUE)

# already in pinpoint pixel analysis?
# spr_wsd <- vect(sf_wsd)
# mapview(spr_bioclim) +
#   mapview(spr_wsd)

# Bioclim data per site
sf_site <- readRDS("data_fmt/sf_site_nc.rds")

sf_site_bioclim <- extract(x = spr_bioclim,
                           y = sf_site,
                           bind = T) %>% 
  st_as_sf() %>% 
  rename(mean_monthly_prec = CHELSA_bio19_1981.2010_V.2.1)

# ggplot() + 
#   geom_sf(data = sf_site_bioclim,
#           aes(color = mean_monthly_prec))

# CHELSA monthly data analysis (HFD)

# spr_test <- rast("data_src/CHELSA_pr_01_2005_V.2.1.tif")
# test <- crop(spr_test, sf_wsd)

fnm <- list.files(path = "data_src",
                  pattern = "CHELSA_pr_\\d{1,2}_2005_V.2.1.tif",
                  full.names = TRUE)

list_crop <- lapply(fnm,
                    FUN = function(file) {
                      ## read raster and crop
                      x <- rast(file) %>% 
                        crop(sf_wsd)
                      
                      ## name raster
                      names(x) <- str_extract(file, "pr_\\d{1,2}")
                      
                      ## return
                      x
                    })

sf_prec <- rast(list_rename)
spr_avg_prec <- mean(sf_prec, na.rm = TRUE)

# mapview(sf_avg_prec,
#         layer.name = "prec")

# exact_extract of the avg monthly prec data
df_prec <- exact_extract(x = spr_avg_prec,
                         y = sf_wsd,
                         fun = "mean",
                         append_cols = c("pid","site","tifid","area",
                                         "x","y","x0","y0","geometry"),
                         progress = FALSE) %>% 
  as_tibble() %>% 
  rename(precipitation = mean)

sf_watershed_prec <- sf_wsd %>% 
  left_join(df_prec,
            by = "site")

ggplot() +
  geom_sf(data = sf_watershed_prec,
          aes(fill = precipitation)) +
  scale_fill_viridis_c()