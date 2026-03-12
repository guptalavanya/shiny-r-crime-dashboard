library(shiny)
library(dplyr)
library(ggplot2)
library(readr)
library(scales)
library(bslib)

# ── Data ──────────────────────────────────────────────────────────────────────
crimes_df <- read_csv("data/crime_data.csv", show_col_types = FALSE)

crime_choices <- c(
  "Violent Crime"      = "violent_per_100k",
  "Homicide"           = "homs_per_100k",
  "Rape"               = "rape_per_100k",
  "Robbery"            = "rob_per_100k",
  "Aggravated Assault" = "agg_ass_per_100k"
)

all_cities <- sort(unique(crimes_df$department_name))
default_cities <- c("Los Angeles", "New York", "Chicago")
default_cities <- default_cities[default_cities %in% all_cities]
if (length(default_cities) == 0) default_cities <- all_cities[1:3]

# ── UI ────────────────────────────────────────────────────────────────────────
ui <- fluidPage(
  title = "U.S. Crime Trends Dashboard",

  # ---- minimal styling ----
  tags$head(
    tags$style(HTML("
      body { background: #ffffff; font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif; color: #222; }
      .navbar-title { font-weight: 700; letter-spacing: 0.04em; }
      .well { background: #f8f9fa; border: 1px solid #e9ecef; border-radius: 6px; }
      .kpi-box { background: #f8f9fa; border-radius: 8px; padding: 18px 20px; text-align: center;
                 border: 1px solid #e0e0e0; margin-bottom: 12px; }
      .kpi-value { font-size: 2rem; font-weight: 700; color: #2c3e50; line-height: 1.1; }
      .kpi-label { font-size: 0.8rem; color: #888; text-transform: uppercase; letter-spacing: 0.06em; margin-top: 4px; }
      .plot-section { margin-top: 8px; }
      h4.section-title { font-size: 0.95rem; font-weight: 600; color: #555;
                          text-transform: uppercase; letter-spacing: 0.06em;
                          border-bottom: 2px solid #e0e0e0; padding-bottom: 6px; margin-bottom: 14px; }
      footer { text-align: center; color: #aaa; font-size: 0.78rem; margin-top: 30px; padding-bottom: 20px; }
    "))
  ),

  # ---- top bar ----
  div(
    style = "background:#2c3e50; color:#fff; padding:16px 24px; margin-bottom:20px;",
    tags$h1("U.S. Crime Trends  ", style = "margin:0; font-size:1.5rem; font-weight:700; display:inline;"),
    tags$span("1975 – 2015 | Rates per 100,000 residents",
              style = "font-size:0.85rem; opacity:0.75; margin-left:10px;")
  ),

  # ---- main layout ----
  fluidRow(

    # ── Sidebar ──
    column(3,
      wellPanel(
        h4("Filters", class = "section-title"),

        selectInput(
          "cities",
          "Select Cities (up to 6)",
          choices  = all_cities,
          selected = default_cities,
          multiple = TRUE,
          selectize = TRUE
        ),

        sliderInput(
          "year_range",
          "Year Range",
          min   = 1975,
          max   = 2015,
          value = c(1975, 2015),
          step  = 1,
          sep   = ""
        ),

        selectInput(
          "crime_type",
          "Crime Metric",
          choices  = crime_choices,
          selected = "violent_per_100k"
        ),

        hr(),
        actionButton("reset", "Reset Filters", width = "100%",
                     style = "background:#2c3e50; color:#fff; border:none; border-radius:4px; font-size:0.85rem;")
      )
    ),

    # ── Main content ──
    column(9,

      # KPI row
      fluidRow(
        column(4, uiOutput("kpi_avg")),
        column(4, uiOutput("kpi_peak")),
        column(4, uiOutput("kpi_cities"))
      ),

      # Trend line chart
      h4("Crime Rate Over Time", class = "section-title", style = "margin-top:10px;"),
      plotOutput("trend_plot", height = "320px"),

      # Bar chart
      h4("Average Rate by City (Selected Period)", class = "section-title", style = "margin-top:22px;"),
      plotOutput("bar_plot", height = "280px"),

      tags$footer("Data: Marshall Project / FBI UCR  ·  U.S. Uniform Crime Reports 1975–2015")
    )
  )
)

# ── Server ────────────────────────────────────────────────────────────────────
server <- function(input, output, session) {

  # ── Reset button ──────────────────────────────────────────────────────────
  observeEvent(input$reset, {
    updateSelectInput(session, "cities",     selected = default_cities)
    updateSliderInput(session, "year_range", value    = c(1975, 2015))
    updateSelectInput(session, "crime_type", selected = "violent_per_100k")
  })

  # ── Reactive filtered data (the required reactive calc) ───────────────────
  filtered_data <- reactive({
    req(input$cities, input$year_range, input$crime_type)

    # Cap cities at 6
    cities_sel <- head(input$cities, 6)

    crimes_df |>
      filter(
        department_name %in% cities_sel,
        year >= input$year_range[1],
        year <= input$year_range[2]
      ) |>
      rename(metric = all_of(input$crime_type)) |>
      select(department_name, year, metric)
  })

  # ── KPI: average rate ──────────────────────────────────────────────────────
  output$kpi_avg <- renderUI({
    df <- filtered_data()
    val <- if (nrow(df) == 0) "—" else formatC(mean(df$metric, na.rm = TRUE), format = "f", digits = 1)
    div(class = "kpi-box",
        div(class = "kpi-value", val),
        div(class = "kpi-label", "Avg Rate / 100k")
    )
  })

  # ── KPI: peak year ────────────────────────────────────────────────────────
  output$kpi_peak <- renderUI({
    df <- filtered_data()
    if (nrow(df) == 0) {
      val <- "—"
    } else {
      val <- df |>
        group_by(year) |>
        summarise(m = mean(metric, na.rm = TRUE), .groups = "drop") |>
        slice_max(m, n = 1) |>
        pull(year)
    }
    div(class = "kpi-box",
        div(class = "kpi-value", val),
        div(class = "kpi-label", "Peak Year")
    )
  })

  # ── KPI: number of cities ─────────────────────────────────────────────────
  output$kpi_cities <- renderUI({
    df <- filtered_data()
    val <- n_distinct(df$department_name)
    div(class = "kpi-box",
        div(class = "kpi-value", val),
        div(class = "kpi-label", "Cities Selected")
    )
  })

  # ── Trend line chart ──────────────────────────────────────────────────────
  output$trend_plot <- renderPlot({
    df <- filtered_data()
    validate(need(nrow(df) > 0, "No data for the selected filters."))

    metric_label <- names(crime_choices)[crime_choices == input$crime_type]

    ggplot(df, aes(x = year, y = metric, colour = department_name)) +
      geom_line(linewidth = 0.9, alpha = 0.85) +
      geom_point(size = 1.8, alpha = 0.7) +
      scale_y_continuous(labels = comma) +
      scale_x_continuous(breaks = seq(1975, 2015, by = 5)) +
      labs(
        x      = "Year",
        y      = paste(metric_label, "(per 100k)"),
        colour = "City"
      ) +
      theme_minimal(base_size = 13) +
      theme(
        legend.position  = "bottom",
        legend.title     = element_text(size = 10),
        panel.grid.minor = element_blank(),
        axis.title       = element_text(size = 11, colour = "#555"),
        plot.background  = element_rect(fill = "white", colour = NA)
      )
  }, bg = "white")

  # ── Bar chart ─────────────────────────────────────────────────────────────
  output$bar_plot <- renderPlot({
    df <- filtered_data()
    validate(need(nrow(df) > 0, "No data for the selected filters."))

    metric_label <- names(crime_choices)[crime_choices == input$crime_type]

    city_summary <- df |>
      group_by(department_name) |>
      summarise(avg_metric = mean(metric, na.rm = TRUE), .groups = "drop") |>
      arrange(desc(avg_metric))

    ggplot(city_summary,
           aes(x = reorder(department_name, avg_metric), y = avg_metric, fill = avg_metric)) +
      geom_col(width = 0.65, show.legend = FALSE) +
      scale_fill_gradient(low = "#a8c9e8", high = "#2c3e50") +
      scale_y_continuous(labels = comma) +
      coord_flip() +
      labs(
        x = NULL,
        y = paste("Avg", metric_label, "(per 100k)")
      ) +
      theme_minimal(base_size = 13) +
      theme(
        panel.grid.minor  = element_blank(),
        panel.grid.major.y = element_blank(),
        axis.title        = element_text(size = 11, colour = "#555"),
        plot.background   = element_rect(fill = "white", colour = NA)
      )
  }, bg = "white")
}

# ── Run ───────────────────────────────────────────────────────────────────────
shinyApp(ui, server)
