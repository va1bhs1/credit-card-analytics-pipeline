# Credit Card Analytics Pipeline

An end-to-end data analytics project simulating the kind of work performed at 
financial services companies like Mastercard, Visa, American Express — starting from messy raw data, cleaning it with Python, analyzing it with SQL, and presenting findings 
in an interactive Power BI dashboard.

## Project Overview

This project models a full analytics pipeline rather than a single step:

Raw messy data (CSV)
↓
Python / Jupyter — data cleaning
↓
Microsoft SQL Server — schema design + data loading
↓
SQL analysis — business questions answered via query
↓
Power BI — interactive dashboard for stakeholders   

The dataset simulates 500 customers, 570 credit card accounts, ~25,000 
transactions, and ~4,800 billing records — deliberately generated with 
realistic data quality issues (duplicates, missing values, inconsistent 
formatting, invalid entries) to practice real-world data cleaning.

## Tech Stack

- **Python (pandas, Jupyter)** — data cleaning and validation
- **Microsoft SQL Server** — relational database, schema design, analytical queries
- **VS Code** — SQL Server (mssql) and Jupyter extensions
- **Power BI Desktop** — interactive dashboard and visualization

## Project Structure

├── data/
│   ├── raw/            # Original messy CSVs
│   └── clean/           # Output of the cleaning notebook
├── notebooks/
│   └── 01_data_cleaning.ipynb
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   └── 03_analysis_queries.sql
├── powerbi/
│   └── amex_dashboard.pbix
├── docs/
├── results/              # Query and dashboard screenshots
└── README.md

## Part 1: Data Cleaning

Raw data was intentionally generated with common real-world quality issues:

| Issue | Example | Fix Applied |
|---|---|---|
| Duplicate records | 12 duplicate customers, 40 duplicate transactions | Dropped by primary key, kept first occurrence |
| Inconsistent text casing | `"gold"`, `"GOLD"`, `"Gld"` all representing "Gold" | Standardized via `.str.title()` + explicit typo mapping |
| Missing values | Blank/NULL emails, missing account status | Filled with clear placeholders (`"unknown@missing.com"`, `"Unknown"`) rather than dropped |
| Invalid numeric entries | Negative/zero credit limits, negative transaction amounts | Corrected where the fix was unambiguous (sign errors), nulled where the true value couldn't be inferred |
| Extreme outliers | Fat-finger transaction amounts 100x normal | Flagged and nulled rather than silently kept or guessed |
| Inconsistent categorical encoding | `paid_on_time` mixing `1`/`0` with `"Y"`/`"N"` | Standardized to integer `1`/`0` |

**Bug caught during cleaning:** an initial version of the segment-cleaning 
logic used a case-sensitive dictionary that missed the typo `"Gld"` (capital 
G). This surfaced visually as an unexpected 4th category in the Power BI bar 
chart — caught by checking the visualization rather than assuming the SQL 
output was correct, then fixed at the root cause in the cleaning notebook 
and re-validated end-to-end.

See `notebooks/01_data_cleaning.ipynb` for the full process.

## Part 2: SQL Analysis

Business questions answered in `sql/03_analysis_queries.sql`:

1. Which customer segments generate the most revenue?
2. How does spending vary by merchant category?
3. What's the month-over-month transaction trend?
4. Which segments show the highest payment delinquency?
5. Who are the top 10 highest-value customers?
6. Can fraud-like transaction clusters be detected using SQL window functions alone?
7. How does transaction size and credit utilization vary by card type?

### Key Findings

1. **Platinum customers (16% of the base) generate roughly 4x the per-customer 
   revenue of Standard customers** — supporting prioritized retention 
   investment in the top tier.
2. **Payment delinquency was fairly consistent across segments** (~10-12%), 
   a mildly counterintuitive result suggesting credit score/income data 
   would be needed to fully explain segment risk differences.
3. **A SQL window-function query (`LAG`, `DATEDIFF`) identified accounts with 
   clusters of high-value transactions in tight time windows** — a common 
   fraud signal. An initial version had false positives from coincidental 
   timing; adding a minimum cluster-size threshold refined this to a clean 
   list of genuinely suspicious accounts.

## Part 3: Power BI Dashboard

An interactive dashboard (`powerbi/amex_dashboard.pbix`) connects directly 
to the SQL Server database and includes:

- KPI cards: total revenue, total customers, total transactions
- Revenue by customer segment (bar chart)
- Monthly spending trend (line chart)
- On-time payment rate by segment (column chart)
- Spending breakdown by merchant category (donut chart)

See `results/` for dashboard screenshots.

## How to Reproduce This Project

1. Run `notebooks/01_data_cleaning.ipynb` to clean the raw data in `data/raw/`
2. Run `sql/01_create_tables.sql` to build the schema in SQL Server
3. Run `sql/02_load_data.sql` to load the cleaned data
4. Run `sql/03_analysis_queries.sql` to reproduce the analysis
5. Open `powerbi/cred_card__dashboard.pbix` in Power BI Desktop and refresh the connection

## Author

Vaibhav Singh — built as a hands-on project to demonstrate the full data 
analytics workflow (cleaning, SQL, and BI) for data analyst roles.