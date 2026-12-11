
############################################
### Functions for Processing Data Tables ###
############################################

#' Process Raw Data and Store to CSV
#' Modified from: https://github.com/wilsonsj100/serc-lateral-flux/blob/dashboard/R/generate_dashboard_outputs.R
#'
#' @param days_to_include integer - number of days to be included in the final outputs
#'
#' @returns NULL - but writes several dfs to CSVs
#' @export
#'
#' @examples
process_raw_data <- function(days_to_include = 100) {
  
  # List files in the local folder
  files <- list.files(here("Data", "Raw"), full.names = T)
  
  # Group by sensor
  files_exo <- files[grepl("Exo", files)]
  files_rad7 <- files[grepl("Rad7", files)]
  files_sontek <- files[grepl("Sontek", files)]
  files_flux <- files[grepl("FLUX", files)] 
  
  TIMEZONE <- "EST" # Used across all
  
  # Select columns for dashboard
  exo_cols <- c(
    "DO (mg/L)",
    "fDOM (RFU)",
    "Conductivity (μS/cm)", 
    "DO (%Sat)",
    "Salinity (ppt)",
    "TDS (mg/L)",
    "pH",
    "Temperature (°C)",
    "Depth (m)"
  )
  
  sontek_cols <- c(
    "Water Depth (m)",
    "Flow Rate (m/s)",
    "Index Velocity (m/s)",
    "Mean Velocity (m/s)"
  )
  
  flux_cols <- c(
    "7810 H2O (ppm)",
    "7810 CH4 (ppm)",
    "7810 Cavity Temperature (°C)",
    "7810 Cavity Pressure (kPa)",
    "7810 Input Voltage (V)",
    "850 CO2 (ppm)",
    "850 H2O (mmol/mol)",
    "850 Cavity Temperature (°C)",
    "850 Cavity Pressure (kPa)"
  )
    
  
  rad7_cols <- c(
    "Relative Humidity (%)",
    "Radon Concentration (Bq/m3)",
    "Radon Concentration Uncertainty (Bq/m3)",
    "Live Time (mins)"
  )
  
  # Process data
  data_exo <- files_exo %>%
    map(read_data) %>%
    bind_rows() %>%
    mutate(
      TIMESTAMP = paste(format(TIMESTAMP, "%Y-%m-%d %H:%M:%S")),
      TIMESTAMP = ymd_hms(TIMESTAMP, tz = TIMEZONE)
    ) %>%
    rename(
      `DO (mg/L)` = ODO_MgL,
      `fDOM (RFU)` = FDOM_RFU,
      `Conductivity (μS/cm)` = Conductivity, 
      `DO (%Sat)` = ODO_sat,
      `Salinity (ppt)` = Salinity_PPT,
      `TDS (mg/L)` = TDS_mg_L,
      `Temperature (°C)` = Temp_C,
      `Depth (m)` = Depth_m
    ) %>%
    select(all_of(c("TIMESTAMP", exo_cols))) %>%
    filter(as.Date(TIMESTAMP) > Sys.Date() - days(days_to_include))
  
  data_sontek <- files_sontek %>%
    map(read_data) %>%
    bind_rows() %>%
    mutate(
      TIMESTAMP = paste(format(TIMESTAMP, "%Y-%m-%d %H:%M:%S")),
      TIMESTAMP = ymd_hms(TIMESTAMP, tz = TIMEZONE)
    ) %>%
    rename(
      `Water Depth (m)` = Water_depth,
      `Flow Rate (m/s)` = Flowrate,
      `Index Velocity (m/s)` = Index_velocity,
      `Mean Velocity (m/s)` = Mean_velocity
    ) %>%
    select(all_of(c("TIMESTAMP", sontek_cols))) %>%
    filter(as.Date(TIMESTAMP) > Sys.Date() - days(days_to_include))
  
  data_rad7 <- files_rad7 %>%
    map(read_data) %>%
    bind_rows() %>%
    mutate(
      TIMESTAMP = paste(format(TIMESTAMP, "%Y-%m-%d %H:%M:%S")),
      TIMESTAMP = ymd_hms(TIMESTAMP, tz = TIMEZONE)
    ) %>%
    rename(
      `Relative Humidity (%)` = RH_sample_Rad7,
      `Radon Concentration (Bq/m3)` = Radon_concentration_Rad7,
      `Radon Concentration Uncertainty (Bq/m3)` = Radon_concentration_uncertainty_Rad7,
      `Live Time (mins)` = Live_Time_Rad7
    ) %>%
    select(all_of(c("TIMESTAMP", rad7_cols))) %>%
    filter(as.Date(TIMESTAMP) > Sys.Date() - days(days_to_include))
  
  data_flux <- files_flux %>%
    map(read_data) %>%
    bind_rows() %>%
    mutate(
      TIMESTAMP = paste(format(TIMESTAMP, "%Y-%m-%d %H:%M:%S")),
      TIMESTAMP = ymd_hms(TIMESTAMP, tz = TIMEZONE)
    ) %>%
    rename(
      `7810 H2O (ppm)` = H2O,
      `7810 CH4 (ppm)` = CH4,
      `7810 Cavity Temperature (°C)` = cavity_t,
      `7810 Cavity Pressure (kPa)` = cavity_p,
      `7810 Input Voltage (V)` = vin,
      `850 CO2 (ppm)` = CO2_LI850,
      `850 H2O (mmol/mol)` = H2O_LI850,
      `850 Cavity Temperature (°C)` = CellTemp_LI850,
      `850 Cavity Pressure (kPa)` = CellPres_LI850
    ) %>%
    select(all_of(c("TIMESTAMP", flux_cols))) %>%
    filter(as.Date(TIMESTAMP) > Sys.Date() - days(days_to_include))
  
  # Output
  write.csv(data_exo,
            here("Data","Processed", "KARBON_EXO.csv"),
            row.names = FALSE
  )
  
  write.csv(data_rad7,
            here("Data","Processed", "KARBON_RADON.csv"),
            row.names = FALSE
  )
  
  write.csv(data_sontek,
            here("Data","Processed", "KARBON_HYDROLOGY.csv"),
            row.names = FALSE
  )
  
  write.csv(data_flux,
            here("Data","Processed", "KARBON_FLUX.csv"),
            row.names = FALSE
  )
}
