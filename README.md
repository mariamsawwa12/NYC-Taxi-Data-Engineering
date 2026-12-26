# NYC Taxi Data Engineering Pipeline

![KNIME](https://img.shields.io/badge/KNIME-Analytics%20Platform-FDD800?style=flat-square)
![SQLite](https://img.shields.io/badge/SQLite-SQL-003B57?style=flat-square)
![Parquet](https://img.shields.io/badge/Apache-Parquet-1675B8?style=flat-square)
![Data](https://img.shields.io/badge/Dataset-NYC%20TLC%202024-F4B400?style=flat-square)

An end-to-end batch data engineering project that transforms NYC Yellow Taxi trip records into validated, enriched and analysis-ready datasets using KNIME and SQLite.

The pipeline covers ingestion, data quality, dimensional modeling, SQL analytics, workflow orchestration, storage benchmarking and evaluation on a separate month of data.

[Project report](docs/project_report.docx) · [Workflows](workflows/) · [SQL queries](sql/) · [Results and screenshots](screenshots/)

## Project highlights

| Metric | Recorded result |
|---|---:|
| Main fact table | 9,212,621 trips |
| Trips with Q1 pickup timestamps | 9,194,227 |
| April evaluation input | 3,514,289 trips |
| April accepted records | 3,414,906 (97.17%) |
| Parquet storage reduction vs. CSV | 84.51% |
| Parquet read-time reduction vs. CSV | 55.01% |

## Architecture

```mermaid
flowchart TD
    A[Monthly trip Parquet files] --> C[KNIME ingestion and validation]
    B[Taxi zone lookup CSV] --> C
    C --> D[Clean Parquet]
    C --> E[Rejected records]
    C --> F[Pickup and dropoff dimensions]
    D --> G[Fact table construction]
    F --> G
    G --> H[Curated Parquet and SQLite]
    H --> I[SQL analytics and visualizations]
    D --> J[CSV vs Parquet benchmark]
```

The main workflow orchestrates cleaning, fact-table construction and SQL analysis through three Call Workflow Service nodes.

![Master pipeline](screenshots/pipeline/master_pipeline.png)

## Dataset

Source: [NYC Taxi & Limousine Commission — Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page).

- **Main processing period:** January–March 2024 Yellow Taxi monthly Parquet files.
- **Independent evaluation input:** April 2024 Yellow Taxi Parquet file.
- **Reference data:** [Taxi Zone Lookup CSV](data/taxi_zone_lookup.csv), containing 265 zone identifiers.

Trip records include timestamps, location IDs, distance and fare information. The lookup provides geographic attributes used to enrich pickup and dropoff locations.

## Data engineering workflow

### 1. Ingestion and data quality

Monthly files are processed using a variable-driven loop. The workflow calculates trip duration, validates timestamps, positive distance, positive duration, nonnegative fare and pickup/dropoff zone matches. Duplicate detection retains a representative record and routes redundant or invalid records to rejected outputs.

Accepted records are stored as Parquet; rejected records are retained separately for inspection.

![Cleaning workflow](screenshots/pipeline/nyc_taxi_cleaning_workflow.png)

### 2. Dimensional modeling

| Table | Grain / purpose |
|---|---|
| Fact trips | One accepted trip per row, with trip measures and location attributes |
| Pickup dimension | Taxi zone reference keyed by pickup location ID |
| Dropoff dimension | Taxi zone reference keyed by dropoff location ID |

Clean monthly files are concatenated and joined to the location dimensions. The enriched fact table is exported as Parquet and loaded into SQLite for analysis.

![Fact workflow](screenshots/pipeline/fact_trips_workflow.png)

### 3. SQL analytics

The [analysis queries](sql/analysis_queries.sql) address six analytical questions.

| Question | Recorded finding |
|---|---|
| Q1 — Busiest pickup zones | Midtown Center: 442,087 trips |
| Q2 — Average duration by pickup zone | JFK Airport: 40.71 minutes |
| Q3 — Frequent pickup/dropoff pairs | Upper East Side South → Upper East Side North: 63,572 trips |
| Q4 — Monthly demand | March: 3,435,077 trips |
| Q5 — Quality validation | All 9,212,621 fact rows passed the four reported SQL checks |
| Q6 — Peak pickup hour | Hour 15: 667,086 trips |

Q4 and Q6 explicitly filter pickup timestamps to January–March 2024. The other queries use the full main fact table, which includes 18,394 records outside that timestamp window. Hour values follow the SQL timestamp conversion; local-time interpretation has not been independently verified.

#### Pickup demand

![Top pickup zones](screenshots/analysis/q1_barchart.png)

#### Monthly demand

| January | February | March |
|---:|---:|---:|
| 2,854,415 | 2,904,735 | 3,435,077 |

![Monthly demand](screenshots/analysis/q4_line_plot.png)

## Performance benchmark

The same January cleaned dataset (2,870,076 rows and 33 columns) was read in CSV and Parquet formats.

| Metric | CSV | Parquet |
|---|---:|---:|
| File size (MiB, approximate) | 587.72 | 91.02 |
| Recorded reader time | 208.551 s | 93.834 s |

Parquet was approximately **2.22× faster to read** and used **84.51% less storage** in this recorded run. Writer time is excluded; these are single-run measurements, not repeated-run averages.

![Benchmark](screenshots/performance/performance_comparison.png)

## Evaluation on new data — April 2024

April was processed separately to assess pipeline reuse on a new monthly input.

| Metric | Result |
|---|---:|
| Raw records | 3,514,289 |
| Accepted records | 3,414,906 |
| Rejected records | 99,383 |
| Fact table records | 3,414,906 |
| Acceptance rate | 97.17% |
| Nonpositive distances | 0 |
| Missing pickup IDs | 0 |
| Nonpositive total amounts | 230 |
| Peak pickup hour | 15 (241,443 trips) |

The additional total-amount check is distinct from the original fare-amount validation rule; the 230 records are findings for further review, not automatically classified as rejected trips.

![April validation](screenshots/evaluation/april_quality_validation.png)

See [evaluation SQL](sql/evaluation_queries.sql) and [evaluation evidence](screenshots/evaluation/).

## Repository structure

```text
NYC-Taxi-Data-Engineering/
├── data/
│   └── taxi_zone_lookup.csv
├── docs/
│   └── project_report.docx
├── screenshots/
│   ├── analysis/
│   ├── evaluation/
│   ├── performance/
│   └── pipeline/
├── sql/
│   ├── analysis_queries.sql
│   └── evaluation_queries.sql
├── workflows/
│   ├── NYC Taxi.knwf
│   ├── build_fact_trips.knwf
│   ├── sql_queries.knwf
│   ├── master_piplinev2.knwf
│   ├── performance_comparison_v2.knwf
│   ├── april evaluation.knwf
│   ├── april_build_fact_trips.knwf
│   └── april_sql_queries.knwf
├── .gitignore
└── README.md
```

## Getting started

### Requirements

- KNIME Analytics Platform with compatible Parquet, database/SQLite and visualization nodes.
- Sufficient local disk space and memory for multi-million-row datasets.
- No cloud account or API credentials are required for this local implementation.

### Setup and execution

1. Clone this repository or download it as ZIP.
2. Download Yellow Taxi trip records for January, February, March and April 2024 from the official TLC dataset page.
3. Import the eight `.knwf` archives into KNIME using its workflow import option.
4. Configure the input and output paths in the readers, writers, file-listing nodes and SQLite connectors. Use the included zone lookup CSV. Create the required raw, clean, rejected, curated and benchmark directories locally.
5. Keep the January–March input files separate from April. Use separate output directories and SQLite databases for the main and evaluation runs.
6. Run `NYC Taxi` → `build_fact_trips` → `sql_queries`. Alternatively, configure the three service targets in `master_piplinev2` and execute the master workflow.
7. Run `performance_comparison_v2` against the regenerated January clean dataset.
8. Run `april evaluation` → `april_build_fact_trips` → `april_sql_queries` using April inputs only.
9. Compare generated results with the report and screenshots.

> **Reproducibility note:** Large raw files, generated datasets and SQLite databases are intentionally excluded from Git. The archived workflows require local path configuration and data regeneration. The published compact archives have not yet been independently re-imported and executed from a fresh workspace; the results above document the original local runs.

## Project documentation

- [Full project report](docs/project_report.docx)
- [Pipeline evidence](screenshots/pipeline/)
- [SQL results and visualizations](screenshots/analysis/)
- [Performance evidence](screenshots/performance/)
- [April evaluation evidence](screenshots/evaluation/)

## Author

**Mariam Abusawwa** — Data Science & Artificial Intelligence  
Data Engineering course project · Al al-Bayt University

