
#####################
### Load Packages ###
#####################

# rsconnect::writeManifest(here("Shiny"))

library(shiny)
library(tidyverse)
library(bslib)
library(plotly)
library(ggplot2)
library(here)

source(here("Shiny", "shiny_functions.R"))

###############
### UI Code ###
###############

ui <- page_fluid(
  
  theme = bs_theme(bootswatch = "sandstone"),
  
  tags$head(
    tags$style(HTML("
      .title-banner {
        background-image: url('images/KimagesCreekDock.jpg');
        background-size: cover;
        background-position: center;
        min-height: 150px;
        color: white;
        padding: 20px;
        margin: 10px;
      }
      .title-banner h1 {
        text-shadow: 0 2px 3px rgba(0,0,0,0.8);
      }
      .nav-pills {
        margin: 10px;
      }
      .tab-content {
        margin: 20px;
      }
      #overview div{
        width: 35vw;
        margin: auto;
        padding: 30px;
        border-radius: 20px;
        background-color: #f8f5f0;
        border-color: #dfd7ca;
        color: #8e8c84;
        border-width: 1px;
        border-style: solid;
      }
      #overview h2{
        text-transform: uppercase;
      }
      img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            border-radius: 10px;
      }
      h3 {
        text-transform: uppercase;
      }
    "))),
  
  # Banner
  div(class = "title-banner",
      h1("KARBON Lateral Flux at Rice Rivers Center")
  ),
  
  navset_pill(
    nav_panel("Overview",
              uiOutput("overview")),
    nav_panel("Exo",
              sidebarLayout(
                sidebarPanel(
                  h3("Date Range"),
                  dateInput("exo_start_date", "Start date"),
                  dateInput("exo_end_date", "End date"),
                  h3("Variables:"),
                  checkboxGroupInput("exo_vars", label=NULL,
                                     choices = c(
                                       "DO (mg/L)",
                                       "fDOM (RFU)",
                                       "Conductivity (μS/cm)", 
                                       "DO (%Sat)",
                                       "Salinity (ppt)",
                                       "TDS (mg/L)",
                                       "pH",
                                       "Temperature (°C)",
                                       "Depth (m)"
                                     ),
                                     selected = c("fDOM (RFU)", "Salinity (ppt)")
                  ), width = 3
                ),
                mainPanel(
                  plotlyOutput("plot_exo",
                               width = "70vw", height = "70vh")
                )
              )
    ),
    nav_panel("ADCP",
              sidebarLayout(
                sidebarPanel(
                  h3("Date Range"),
                  dateInput("adcp_start_date", "Start date"),
                  dateInput("adcp_end_date", "End date"),
                  h3("Variables:"),
                  checkboxGroupInput("adcp_vars", label=NULL,
                                     choices = c(
                                       "Water Depth (m)",
                                       "Flow Rate (m/s)",
                                       "Index Velocity (m/s)",
                                       "Mean Velocity (m/s)"
                                     ),
                                     selected = c("Water Depth (m)", "Index Velocity (m/s)")
                  ), width = 3
                ),
                mainPanel(
                  plotlyOutput("plot_adcp",
                               width = "70vw", height = "70vh")
                )
              )
    ),
    nav_panel("Flux",
              sidebarLayout(
                sidebarPanel(
                  h3("Date Range"),
                  dateInput("flux_start_date", "Start date"),
                  dateInput("flux_end_date", "End date"),
                  h3("Variables:"),
                  checkboxGroupInput("flux_vars", label=NULL,
                                     choices = c(
                                       "7810 H2O (ppm)",
                                       "7810 CH4 (ppm)",
                                       "7810 Cavity Temperature (°C)",
                                       "7810 Cavity Pressure (kPa)",
                                       "7810 Input Voltage (V)",
                                       "850 CO2 (ppm)",
                                       "850 H2O (mmol/mol)",
                                       "850 Cavity Temperature (°C)",
                                       "850 Cavity Pressure (kPa)"
                                     ),
                                     selected = c("7810 CH4 (ppm)", "850 CO2 (ppm)")
                  ), width = 3
              ),
              mainPanel(
                plotlyOutput("plot_flux",
                             width = "70vw", height = "70vh")
              )
            )
    ),
    nav_panel("Rad7",
              sidebarLayout(
                sidebarPanel(
                  h3("Date Range"),
                  dateInput("rad7_start_date", "Start date"),
                  dateInput("rad7_end_date", "End date"),
                  h3("Variables:"),
                  checkboxGroupInput("rad7_vars", label=NULL,
                                     choices <- c(
                                       "Relative Humidity (%)",
                                       "Radon Concentration (Bq/m3)",
                                       "Radon Concentration Uncertainty (Bq/m3)",
                                       "Live Time (mins)"
                                      ),
                                     selected = c("Radon Concentration (Bq/m3)", "Radon Concentration Uncertainty (Bq/m3)")
                  ), width = 3
                ),
                mainPanel(
                  plotlyOutput("plot_rad7",
                               width = "70vw", height = "70vh")
                )
              )
    )
  )
)

server <- function(input, output, session) {
  # Grab data
  # exo <- read_csv("https://raw.githubusercontent.com/VCU-Rice-Rivers-Center/KARBON-LateralFlux/refs/heads/create-yaml/Data/Processed/KARBON_EXO.csv")
  # flux <- read_csv("https://raw.githubusercontent.com/VCU-Rice-Rivers-Center/KARBON-LateralFlux/refs/heads/create-yaml/Data/Processed/KARBON_FLUX.csv")
  # adcp <- read_csv("https://raw.githubusercontent.com/VCU-Rice-Rivers-Center/KARBON-LateralFlux/refs/heads/create-yaml/Data/Processed/KARBON_HYDROLOGY.csv")
  # rad7 <- read_csv("https://raw.githubusercontent.com/VCU-Rice-Rivers-Center/KARBON-LateralFlux/refs/heads/create-yaml/Data/Processed/KARBON_RADON.csv")
  
  exo <- read_csv(here("Data", "Processed", "KARBON_EXO.csv"))
  flux <- read_csv(here("Data", "Processed", "KARBON_FLUX.csv"))
  adcp <- read_csv(here("Data", "Processed", "KARBON_HYDROLOGY.csv"))
  rad7 <- read_csv(here("Data", "Processed", "KARBON_RADON.csv"))


  min_date <- min(c(exo$TIMESTAMP, flux$TIMESTAMP, adcp$TIMESTAMP, rad7$TIMESTAMP), na.rm = TRUE) %>% as_date()
  max_date <- max(c(exo$TIMESTAMP, flux$TIMESTAMP, adcp$TIMESTAMP, rad7$TIMESTAMP), na.rm = TRUE) %>% as_date()
  
  # Set initial values for all date inputs across all tabs
  tabs <- c("exo", "adcp", "flux", "rad7")
  for (tab in tabs) {
    updateDateInput(session, paste0(tab, "_start_date"), value = max_date - days(7), min = min_date, max = Sys.Date())
    updateDateInput(session, paste0(tab, "_end_date"), value = max_date, min = min_date, max = Sys.Date())
  }
  
  # Synchronize start dates across all tabs when any start date changes
  lapply(tabs, function(tab) {
    observeEvent(input[[paste0(tab, "_start_date")]], {
      new_start <- input[[paste0(tab, "_start_date")]]
      for (target in setdiff(tabs, tab)) {
        if (!is.null(input[[paste0(target, "_start_date")]]) && 
            input[[paste0(target, "_start_date")]] != new_start) {
          updateDateInput(session, paste0(target, "_start_date"), value = new_start)
        }
      }
    }, ignoreInit = TRUE)
  })
  
  # Synchronize end dates across all tabs when any end date changes
  lapply(tabs, function(tab) {
    observeEvent(input[[paste0(tab, "_end_date")]], {
      new_end <- input[[paste0(tab, "_end_date")]]
      for (target in setdiff(tabs, tab)) {
        if (!is.null(input[[paste0(target, "_end_date")]]) && 
            input[[paste0(target, "_end_date")]] != new_end) {
          updateDateInput(session, paste0(target, "_end_date"), value = new_end)
        }
      }
    }, ignoreInit = TRUE)
  })
  
  # Most recent TIMESTAMP per instrument: 
  exo_ts <- max(exo$TIMESTAMP)
  flux_ts <- max(flux$TIMESTAMP)
  adcp_ts <- max(adcp$TIMESTAMP)
  rad7_ts <- max(rad7$TIMESTAMP)
  
  output$overview <- renderUI({
    
    formatted_text <- paste(
      "<div><h2>Latest Data</h2></br>
      <ul>
      <li><b>Exo2 Water Quality Sonde:</b> ",
      format(exo_ts), "</li>
      <li><b>LI-850 and LI-7810 Gas Analyzers:</b> ",
      format(flux_ts), "</li>
      <li><b>Sontek ADCP Sensor:</b> ",
      format(adcp_ts), "</li>
      <li><b>Durridge Rad7 Radon Detector:</b> ",
      format(rad7_ts), "</li></ul>
      <img src = 'images/KimagesCreekDock.jpg'/></div>"
    )
    
    HTML(formatted_text)
  })
  
  output$plot_flux <- renderPlotly({
    make_plot(flux, input$flux_vars, input$exo_start_date, input$exo_end_date)
  })
  
  output$plot_rad7 <- renderPlotly({
    make_plot(rad7, input$rad7_vars, input$exo_start_date, input$exo_end_date)
  })
  
  output$plot_adcp <- renderPlotly({
    make_plot(adcp, input$adcp_vars, input$exo_start_date, input$exo_end_date)
  })
  
  output$plot_exo <- renderPlotly({
    make_plot(exo, input$exo_vars, input$exo_start_date, input$exo_end_date)
  })
  
}

shinyApp(ui, server)
