# U.S. Crime Trends – Shiny for R Dashboard

An interactive R Shiny dashboard visualising U.S. crime rates from 1975 to 2015 across 68 major police departments. This application is the individual-assignment counterpart to the group Python Shiny dashboard [DSCI-532\_2026\_38\_crime-dashboard](https://github.com/UBC-MDS/DSCI-532_2026_38_crime-dashboard).

> **Live app:** https://019ce342-f811-4e99-141a-dd2878a3dac6.share.connect.posit.cloud

---

## Features

| Feature | Details |
|---------|---------|
| **Input – City selector** | Multi-select (up to 6 cities) |
| **Input – Year range slider** | 1975 – 2015 |
| **Input – Crime metric** | Violent Crime, Homicide, Rape, Robbery, Aggravated Assault |
| **Reactive data frame** | Filters the master CSV reactively on every input change |
| **Output – KPI boxes** | Average rate, peak year, cities selected |
| **Output – Trend line chart** | Crime rate over time per selected city |
| **Output – Bar chart** | Average rate by city for selected period |

---

## Data

The dataset (`data/crime_data.csv`) is derived from the [Marshall Project](https://github.com/themarshallproject/city-crime) / FBI Uniform Crime Reporting (UCR) programme and covers 68 U.S. police departments from 1975 to 2015.

---

## Installation & Running Locally

### Prerequisites

- **R ≥ 4.1**
- The following R packages (all on CRAN):

```r
install.packages(c("shiny", "dplyr", "ggplot2", "readr", "scales", "bslib"))
```

### Run

Clone the repository and launch the app:

```bash
git clone https://github.com/guptalavanya/shiny-r-crime-dashboard.git
cd shiny-r-crime-dashboard
```

Then in R / RStudio:

```r
shiny::runApp()
```

Or from the terminal:

```bash
Rscript -e "shiny::runApp('.')"
```

The app will open at `http://127.0.0.1:<port>` in your default browser.

---

## Deployment

The app is deployed on **Posit Connect Cloud**.  
Deployment is handled via `rsconnect`:

```r
install.packages("rsconnect")
rsconnect::deployApp(appName = "crime-dashboard")
```

---

## Project Structure

```
.
├── app.R               # Main Shiny application
├── data/
│   └── crime_data.csv  # UCR crime dataset (1975–2015)
└── README.md
```

---

## About

Created by **Lavanya Gupta** as part of DSCI 532 (Data Visualization II) at UBC's Master of Data Science programme, March 2026.
