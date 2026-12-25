# COVID-19 Data Analysis

**A MySQL and Power BI project exploring COVID-19 cases, deaths and vaccinations by country.**

This project loads two COVID-19 datasets into MySQL and analyses them with SQL: aggregates, joins, subqueries, CTEs, window functions and stored procedures. A Power BI report on top of the same database is in progress. The main result so far is `covid_risk`, a stored procedure that classifies each country as *High* or *Low* for infection and death rates against thresholds you choose.

> **Status:** the SQL script is complete. The Power BI report is in progress.

## At a glance

```mermaid
flowchart LR
    A["CSV files<br/>deaths + vaccinations"] --> B[("MySQL<br/>covid_deaths schema")]
    B --> C["SQL analysis<br/>25 queries incl. 2 stored procedures<br/>+ 4 data checks"]
    B --> D["Power BI report<br/>in progress"]
```

Example output of `CALL covid_risk('Australia,India,China', 2, 1.75);`
(infection limit 2%, death limit 1.75%):

| Country | Infection rate (%) | Death rate (%) | Infection category | Death category |
|---|---|---|---|---|
| India | 1.39 | 1.11 | Low Infection | Low Death Rate |
| Australia | 0.12 | 3.05 | Low Infection | High Death Rate |
| China | 0.01 | 4.73 | Low Infection | High Death Rate |

## Data notes

* **Source:** [Our World in Data – COVID-19 dataset](https://ourworldindata.org/coronavirus), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
* **Files used:** `CovidDeaths.csv` and `CovidVaccinations.csv`, an older snapshot of that dataset, taken from [the COVID-19 SQL portfolio project by Alex The Analyst](https://www.youtube.com/watch?v=qfyynHBFOsM&list=PLUaB-1hjhk8H48Pj32z4GZgGWyylqv85f).
* **Latest data:** [OWID data catalog (CSV)](https://catalog.ourworldindata.org/garden/covid/latest/compact/compact.csv). It runs later than the snapshot used here, so results will differ.
* **Date range:** 2020-01-01 to 2021-04-30
* The vaccinations CSV leaves missing values blank, and they are loaded as NULL. The deaths CSV records missing values as 0, so territories with no recorded cases show 0%.
* Dates in both CSV files are dd/mm/yyyy and are converted on load.
* Rows with a blank `continent` are aggregates (World, continents), not countries.
* `total_cases` and `total_deaths` are running totals, so use `MAX()` per country, never `SUM()`.
* The CSV files are not included in this repository (excluded by `.gitignore`).

## How to run it

**You need:** MySQL 8 and MySQL Workbench, plus the two CSV files (`CovidDeaths.csv` and `CovidVaccinations.csv`).

1. Open `covid_queries.sql` in Workbench.
2. In the two `LOAD DATA LOCAL INFILE` statements, change the file paths to where your CSVs are saved. The file paths are placeholders and should be updated to match the location of your CSV files.
3. Enable local loading on both sides: run SET GLOBAL local_infile = 1; and add OPT_LOCAL_INFILE=1 under Advanced in your Workbench connection settings.
4. Run the **setup section** once. It creates the `covid_deaths` database and both tables, then loads the data. Running it again duplicates rows.
5. Run the rest of the script query by query. Queries 1 to 29 are numbered and commented.
6. Try the stored procedure:
   ```sql
   USE covid_deaths;
   CALL covid_risk(NULL, 2, 1);
   ```
   The first argument is a comma-separated country list with no spaces after the commas, or `NULL` for all countries.

## Working on it

```
├── covid_queries.sql   # Setup, data load, 25 analysis queries (incl. 2 stored procedures), 5 data checks
├── .gitignore          # Excludes the CSV data files
└── README.md
```

To make a change:

```bash
git clone https://github.com/Deskaka/Covid-sql.git
cd Covid-sql
git switch -c my-change
```

Make one change at a time, run the query in Workbench to check it, then commit with a message that says what changed:

```bash
git add covid_queries.sql
git commit -m "Describe the change here"
git push -u origin my-change
```

Then open a pull request on GitHub.

## Roadmap

- [x] Load both datasets into MySQL
- [x] SQL analysis and stored procedures
- [x] Power BI connected to MySQL, with overview and risk pages built
- [ ] Clean the data in Power Query
- [ ] Add a date table and a vaccination page in Power BI
- [ ] Add report screenshots and the Power BI file to this repository

## Acknowledgements

The dataset and the initial setup (finding the data and loading it into MySQL) come from the COVID-19 SQL portfolio project by Alex The Analyst. I stopped following the video after the setup, and the queries, stored procedures and Power BI report are my own work. Data from Our World in Data.

## Author

[Deskaka](https://github.com/Deskaka)
