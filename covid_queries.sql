-- =====================================================================
-- COVID-19 DATA ANALYSIS (MySQL 8)
-- Schema:  covid_deaths
-- Tables:  covid_deaths_full, covid_vaccinations
--
-- Notes
--   * total_cases / total_deaths are RUNNING TOTALS. Use MAX() per
--     country, never SUM().
--   * Rows with a blank continent are aggregates (World, Europe, etc.),
--     not countries. Country-level queries use: continent <> ''
--   * The setup section empties each table before loading it, so it is
--     safe to re-run.
--   * Change the file paths in the two LOAD DATA statements to where
--     your CSVs are saved. Local loading must be enabled on both the
--     server (SET GLOBAL local_infile = 1) and the client
--     (OPT_LOCAL_INFILE=1 in the Workbench connection settings).
-- =====================================================================


-- =====================================================================
-- SECTION 0: SETUP
-- =====================================================================

CREATE DATABASE IF NOT EXISTS covid_deaths;
USE covid_deaths;

CREATE TABLE IF NOT EXISTS covid_deaths_full (
    iso_code VARCHAR(20),
    continent VARCHAR(50),
    location VARCHAR(100),
    date DATE,
    total_cases DOUBLE,
    new_cases DOUBLE,
    new_cases_smoothed DOUBLE,
    total_deaths DOUBLE,
    new_deaths DOUBLE,
    new_deaths_smoothed DOUBLE,
    total_cases_per_million DOUBLE,
    new_cases_per_million DOUBLE,
    new_cases_smoothed_per_million DOUBLE,
    total_deaths_per_million DOUBLE,
    new_deaths_per_million DOUBLE,
    new_deaths_smoothed_per_million DOUBLE,
    reproduction_rate DOUBLE,
    icu_patients DOUBLE,
    icu_patients_per_million DOUBLE,
    hosp_patients DOUBLE,
    hosp_patients_per_million DOUBLE,
    weekly_icu_admissions DOUBLE,
    weekly_icu_admissions_per_million DOUBLE,
    weekly_hosp_admissions DOUBLE,
    weekly_hosp_admissions_per_million DOUBLE,
    new_tests DOUBLE,
    total_tests DOUBLE,
    total_tests_per_thousand DOUBLE,
    new_tests_per_thousand DOUBLE,
    new_tests_smoothed DOUBLE,
    new_tests_smoothed_per_thousand DOUBLE,
    positive_rate DOUBLE,
    tests_per_case DOUBLE,
    tests_units VARCHAR(100),
    total_vaccinations DOUBLE,
    people_vaccinated DOUBLE,
    people_fully_vaccinated DOUBLE,
    new_vaccinations DOUBLE,
    new_vaccinations_smoothed DOUBLE,
    total_vaccinations_per_hundred DOUBLE,
    people_vaccinated_per_hundred DOUBLE,
    people_fully_vaccinated_per_hundred DOUBLE,
    new_vaccinations_smoothed_per_million DOUBLE,
    stringency_index DOUBLE,
    population DOUBLE,
    population_density DOUBLE,
    median_age DOUBLE,
    aged_65_older DOUBLE,
    aged_70_older DOUBLE,
    gdp_per_capita DOUBLE,
    extreme_poverty DOUBLE,
    cardiovasc_death_rate DOUBLE,
    diabetes_prevalence DOUBLE,
    female_smokers DOUBLE,
    male_smokers DOUBLE,
    handwashing_facilities DOUBLE,
    hospital_beds_per_thousand DOUBLE,
    life_expectancy DOUBLE,
    human_development_index DOUBLE
);

-- The column list below is taken from the LOAD DATA statement for this
-- table. If your existing covid_vaccinations table differs, check it
-- with: SHOW CREATE TABLE covid_vaccinations;
CREATE TABLE IF NOT EXISTS covid_vaccinations (
    iso_code VARCHAR(20),
    continent VARCHAR(50),
    location VARCHAR(100),
    date DATE,
    new_tests DOUBLE,
    total_tests DOUBLE,
    total_tests_per_thousand DOUBLE,
    new_tests_per_thousand DOUBLE,
    new_tests_smoothed DOUBLE,
    new_tests_smoothed_per_thousand DOUBLE,
    positive_rate DOUBLE,
    tests_per_case DOUBLE,
    tests_units VARCHAR(100),
    total_vaccinations DOUBLE,
    people_vaccinated DOUBLE,
    people_fully_vaccinated DOUBLE,
    new_vaccinations DOUBLE,
    new_vaccinations_smoothed DOUBLE,
    total_vaccinations_per_hundred DOUBLE,
    people_vaccinated_per_hundred DOUBLE,
    people_fully_vaccinated_per_hundred DOUBLE,
    new_vaccinations_smoothed_per_million DOUBLE,
    stringency_index DOUBLE,
    population_density DOUBLE,
    median_age DOUBLE,
    aged_65_older DOUBLE,
    aged_70_older DOUBLE,
    gdp_per_capita DOUBLE,
    extreme_poverty DOUBLE,
    cardiovasc_death_rate DOUBLE,
    diabetes_prevalence DOUBLE,
    female_smokers DOUBLE,
    male_smokers DOUBLE,
    handwashing_facilities DOUBLE,
    hospital_beds_per_thousand DOUBLE,
    life_expectancy DOUBLE,
    human_development_index DOUBLE
);

-- Allow loading local CSV files, then confirm the setting is ON.
SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

-- NOTE: change the file paths below to wherever your CSVs are saved.
-- Dates in the deaths CSV are dd/mm/yyyy, so they are converted with STR_TO_DATE on load.
TRUNCATE TABLE covid_deaths_full;
LOAD DATA LOCAL INFILE '/path/to/CovidDeaths.csv'
INTO TABLE covid_deaths_full
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(    iso_code, continent, location, @date, total_cases, new_cases,
    new_cases_smoothed, total_deaths, new_deaths, new_deaths_smoothed,
    total_cases_per_million, new_cases_per_million,
    new_cases_smoothed_per_million, total_deaths_per_million,
    new_deaths_per_million, new_deaths_smoothed_per_million,
    reproduction_rate, icu_patients, icu_patients_per_million,
    hosp_patients, hosp_patients_per_million, weekly_icu_admissions,
    weekly_icu_admissions_per_million, weekly_hosp_admissions,
    weekly_hosp_admissions_per_million, new_tests, total_tests,
    total_tests_per_thousand, new_tests_per_thousand, new_tests_smoothed,
    new_tests_smoothed_per_thousand, positive_rate, tests_per_case,
    tests_units, total_vaccinations, people_vaccinated,
    people_fully_vaccinated, new_vaccinations, new_vaccinations_smoothed,
    total_vaccinations_per_hundred, people_vaccinated_per_hundred,
    people_fully_vaccinated_per_hundred, new_vaccinations_smoothed_per_million,
    stringency_index, population, population_density, median_age,
    aged_65_older, aged_70_older, gdp_per_capita, extreme_poverty,
    cardiovasc_death_rate, diabetes_prevalence, female_smokers,
    male_smokers, handwashing_facilities, hospital_beds_per_thousand,
    life_expectancy, human_development_index)
SET date = STR_TO_DATE(@date, '%d/%m/%Y');
SHOW WARNINGS LIMIT 10;

-- Dates in this file are dd/mm/yyyy, so they are converted with STR_TO_DATE.
-- Blank cells in this file are loaded as NULL.
TRUNCATE TABLE covid_vaccinations;
LOAD DATA LOCAL INFILE '/path/to/CovidVaccinations.csv'
INTO TABLE covid_vaccinations
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    iso_code, continent, location, @date,
    @new_tests, @total_tests, @total_tests_per_thousand,
    @new_tests_per_thousand, @new_tests_smoothed,
    @new_tests_smoothed_per_thousand, @positive_rate, @tests_per_case,
    tests_units,
    @total_vaccinations, @people_vaccinated, @people_fully_vaccinated,
    @new_vaccinations, @new_vaccinations_smoothed,
    @total_vaccinations_per_hundred, @people_vaccinated_per_hundred,
    @people_fully_vaccinated_per_hundred,
    @new_vaccinations_smoothed_per_million, @stringency_index,
    @population_density, @median_age, @aged_65_older, @aged_70_older,
    @gdp_per_capita, @extreme_poverty, @cardiovasc_death_rate,
    @diabetes_prevalence, @female_smokers, @male_smokers,
    @handwashing_facilities, @hospital_beds_per_thousand,
    @life_expectancy, @human_development_index
)
SET date = STR_TO_DATE(@date, '%d/%m/%Y'),
    new_tests = NULLIF(@new_tests, ''),
    total_tests = NULLIF(@total_tests, ''),
    total_tests_per_thousand = NULLIF(@total_tests_per_thousand, ''),
    new_tests_per_thousand = NULLIF(@new_tests_per_thousand, ''),
    new_tests_smoothed = NULLIF(@new_tests_smoothed, ''),
    new_tests_smoothed_per_thousand = NULLIF(@new_tests_smoothed_per_thousand, ''),
    positive_rate = NULLIF(@positive_rate, ''),
    tests_per_case = NULLIF(@tests_per_case, ''),
    total_vaccinations = NULLIF(@total_vaccinations, ''),
    people_vaccinated = NULLIF(@people_vaccinated, ''),
    people_fully_vaccinated = NULLIF(@people_fully_vaccinated, ''),
    new_vaccinations = NULLIF(@new_vaccinations, ''),
    new_vaccinations_smoothed = NULLIF(@new_vaccinations_smoothed, ''),
    total_vaccinations_per_hundred = NULLIF(@total_vaccinations_per_hundred, ''),
    people_vaccinated_per_hundred = NULLIF(@people_vaccinated_per_hundred, ''),
    people_fully_vaccinated_per_hundred = NULLIF(@people_fully_vaccinated_per_hundred, ''),
    new_vaccinations_smoothed_per_million = NULLIF(@new_vaccinations_smoothed_per_million, ''),
    stringency_index = NULLIF(@stringency_index, ''),
    population_density = NULLIF(@population_density, ''),
    median_age = NULLIF(@median_age, ''),
    aged_65_older = NULLIF(@aged_65_older, ''),
    aged_70_older = NULLIF(@aged_70_older, ''),
    gdp_per_capita = NULLIF(@gdp_per_capita, ''),
    extreme_poverty = NULLIF(@extreme_poverty, ''),
    cardiovasc_death_rate = NULLIF(@cardiovasc_death_rate, ''),
    diabetes_prevalence = NULLIF(@diabetes_prevalence, ''),
    female_smokers = NULLIF(@female_smokers, ''),
    male_smokers = NULLIF(@male_smokers, ''),
    handwashing_facilities = NULLIF(@handwashing_facilities, ''),
    hospital_beds_per_thousand = NULLIF(@hospital_beds_per_thousand, ''),
    life_expectancy = NULLIF(@life_expectancy, ''),
    human_development_index = NULLIF(@human_development_index, '');


-- Quick look at both tables after loading.
SELECT * FROM covid_deaths_full LIMIT 100;
SELECT * FROM covid_vaccinations LIMIT 100;



-- =====================================================================
-- SECTION 1: TOTALS AND DATE RANGE
-- =====================================================================

-- 1. Highest total cases for each country
-- Ranks countries by their maximum recorded total cases. World and
-- continent rows are excluded with continent <> ''.
SELECT 
    location,
    MAX(total_cases) AS highest_total_cases
FROM covid_deaths_full
WHERE continent <> ''
GROUP BY location
ORDER BY highest_total_cases DESC;


-- 2. Days with the highest new cases in China
-- Lists China's daily new cases from highest to lowest.
SELECT 
    date, 
    location, 
    MAX(new_cases) AS highest_new_cases
FROM covid_deaths_full
WHERE location = 'China'
GROUP BY location, date
ORDER BY highest_new_cases DESC;


-- 3. Date range covered by the data
-- Shows the first and last date in the deaths table.
SELECT 
    MIN(date) AS first_date,
    MAX(date) AS last_date
FROM covid_deaths_full;


-- =====================================================================
-- SECTION 2: DEATH AND INFECTION RATES
-- =====================================================================

-- 4. Death percentage for each location by date
-- Shows the percentage of confirmed cases that resulted in death,
-- for every location and date. Includes aggregate rows.
SELECT DISTINCT 
    date, 
    location, 
    total_deaths, 
    total_cases, 
    (total_deaths / total_cases) * 100 AS death_percentage
FROM covid_deaths_full
WHERE total_cases > 0
ORDER BY location, date;


-- 5. World death percentage by date
-- Shows how the world death percentage changed over time.
SELECT DISTINCT 
    date, 
    total_cases, 
    total_deaths,
    (total_deaths / total_cases) * 100 AS world_death_percentage
FROM covid_deaths_full
WHERE location = 'World'
AND total_cases > 0
ORDER BY date;


-- 6. World infection percentage by date
-- Shows total cases as a percentage of the world population over time.
SELECT DISTINCT 
    date, 
    total_cases, 
    population,
    (total_cases / population) * 100 AS world_infection_percentage
FROM covid_deaths_full
WHERE location = 'World'
AND total_cases > 0
AND population > 0
ORDER BY date;


-- 7. Daily COVID cases and deaths in Australia
-- Shows total/new cases and total/new deaths for Australia, ordered by date.
SELECT 
    date, 
    location,
    total_cases, 
    new_cases, 
    total_deaths, 
    new_deaths
FROM covid_deaths_full
WHERE location = 'Australia'
ORDER BY date;


-- 8. World total cases and deaths by date
-- Shows the world COVID totals for each date, most recent dates first.
SELECT 
    date, 
    location, 
    total_cases AS world_cases, 
    total_deaths AS world_deaths
FROM covid_deaths_full
WHERE location = 'World'
ORDER BY date DESC;


-- 9. Countries by infection percentage
-- Shows the highest total cases as a percentage of population for each
-- country, excluding world/continent rows and zero-population rows.
SELECT 
    location, 
    population, 
    MAX(total_cases) AS total_cases,
    (MAX(total_cases) / population) * 100 AS infection_percentage
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location, population
ORDER BY infection_percentage DESC;


-- 10. Highest death count for each country
-- Shows the maximum recorded total deaths for each country,
-- excluding world/continent rows.
SELECT 
    location, 
    MAX(total_deaths) AS highest_death_count
FROM covid_deaths_full
WHERE continent <> ''
GROUP BY location
ORDER BY highest_death_count DESC;


-- 11. Countries where more than 10% of the population was infected
-- Uses CASE to label each country YES or NO depending on whether its
-- infection percentage exceeded 10%. YES countries are listed first.
SELECT 
    location, 
    population, 
    MAX(total_cases) AS highest_total_cases,
    (MAX(total_cases) / population) * 100 AS highest_infection_percentage,
    CASE 
        WHEN (MAX(total_cases) / population) * 100 > 10 THEN 'YES'
        ELSE 'NO'
    END AS ten_percent_infected 
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location, population
ORDER BY ten_percent_infected = 'NO',
highest_infection_percentage DESC;


-- 12. Case fatality rate for each country
-- Shows each country's highest total deaths as a percentage of its
-- highest total cases (deaths / cases, not deaths / population).
SELECT 
    location, 
    MAX(total_cases) AS total_cases, 
    MAX(total_deaths) AS highest_total_deaths, 
    (MAX(total_deaths) / MAX(total_cases)) * 100 AS case_fatality_rate_percent
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location
ORDER BY case_fatality_rate_percent DESC;


-- =====================================================================
-- SECTION 3: COMPARISONS USING SUBQUERIES
-- =====================================================================

-- 13. Countries with a higher infection rate than the global rate
-- The subquery calculates the World infection rate once, and HAVING
-- keeps only countries above it.
SELECT 
    location, 
    MAX(total_cases) AS total_cases, 
    population,
    (MAX(total_cases) / population) * 100 AS country_infection_rate,
    (
        SELECT (MAX(total_cases) / MAX(population)) * 100
        FROM covid_deaths_full
        WHERE location = 'World'
    ) AS global_avg
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location, population
HAVING country_infection_rate > global_avg
ORDER BY country_infection_rate DESC;


-- 14. Countries with fewer total cases than Australia
-- Subqueries return Australia's highest cases and population so each
-- country can be compared against them.
SELECT 
    t.country,
    FORMAT(t.population, 0) AS population,
    FORMAT(t.total_cases, 0) AS total_cases,
    FORMAT(t.aus_cases, 0) AS aus_cases,
    FORMAT(t.australia_population, 0) AS australia_population
FROM (
    SELECT 
        location AS country, 
        population, 
        MAX(total_cases) AS total_cases,
        (
            SELECT MAX(total_cases)
            FROM covid_deaths_full
            WHERE location = 'Australia'
        ) AS aus_cases,
        (
            SELECT MAX(population)
            FROM covid_deaths_full
            WHERE location = 'Australia'
        ) AS australia_population
    FROM covid_deaths_full
    WHERE continent <> ''
    AND population > 0
    GROUP BY location, population
    HAVING total_cases < aus_cases
) AS t 
ORDER BY t.total_cases DESC;


-- 15. Countries with a higher infection rate than India and China
-- The nested subquery finds the higher of India's and China's infection
-- rates, and the outer query keeps countries above that value.
SELECT 
    location, 
    population, 
    (MAX(total_cases) / population) * 100 AS infection_rate,
    (
        SELECT MAX(ind_chi_rate)
        FROM (
            SELECT 
                location,
                (MAX(total_cases) / population) * 100 AS ind_chi_rate
            FROM covid_deaths_full
            WHERE location IN ('India', 'China')
            AND continent <> ''
            AND population > 0
            GROUP BY location, population
        ) AS ind_chi_summary
    ) AS india_china_highest_infection_rate
FROM covid_deaths_full 
WHERE continent <> ''
AND population > 0
GROUP BY location, population
HAVING infection_rate > india_china_highest_infection_rate
ORDER BY infection_rate DESC;


-- =====================================================================
-- SECTION 4: STORED PROCEDURES
-- =====================================================================

-- 16. Stored procedure: COVID statistics for a selected country
-- Returns daily cases and deaths for any country provided by the user.
DROP PROCEDURE IF EXISTS country_stats;

DELIMITER $$

CREATE PROCEDURE country_stats(IN country_name VARCHAR(100))
BEGIN
    SELECT 
        date,
        location,
        total_cases,
        new_cases,
        total_deaths,
        new_deaths
    FROM covid_deaths_full
    WHERE country_name = location
    AND continent <> ''
    ORDER BY date;
END $$

DELIMITER ;

CALL country_stats('Bangladesh');


-- 17. Stored procedure: classify COVID risk by country
-- Returns infection and death rates for one or more selected countries
-- and classifies them as High or Low using user-defined thresholds.
--
--   infection_rate > infection_limit -> 'High Infection', else 'Low Infection'
--   death_rate     > death_limit     -> 'High Death Rate', else 'Low Death Rate'
--
-- Parameters
--   country_name     comma-separated list with NO spaces after the commas
--                    (e.g. 'Australia,India,China'), or NULL for all countries
--   infection_limit  infection rate threshold, in percent
--   death_limit      death rate threshold, in percent
DROP PROCEDURE IF EXISTS covid_risk;

DELIMITER $$

CREATE PROCEDURE covid_risk(
    IN country_name VARCHAR(1000),
    IN infection_limit DOUBLE,
    IN death_limit DOUBLE
)
BEGIN
    SELECT 
        location,
        population,
        (MAX(total_cases) / population) * 100 AS infection_rate,
        (MAX(total_deaths) / MAX(total_cases)) * 100 AS death_rate,

        CASE
            WHEN (MAX(total_cases) / population) * 100 > infection_limit
            THEN 'High Infection'
            ELSE 'Low Infection'
        END AS infection_category,

        CASE
            WHEN (MAX(total_deaths) / MAX(total_cases)) * 100 > death_limit
            THEN 'High Death Rate'
            ELSE 'Low Death Rate'
        END AS death_category

    FROM covid_deaths_full
    WHERE continent <> ''
    AND population > 0
    AND (
        country_name IS NULL
        OR FIND_IN_SET(location, country_name)
    )
    GROUP BY location, population
    ORDER BY infection_rate DESC;
END $$

DELIMITER ;

-- Analyse all countries using custom infection and death thresholds
CALL covid_risk(NULL, 2, 1);

-- Analyse selected countries using custom infection and death thresholds
CALL covid_risk('Australia,India,China', 2, 1.75);


-- =====================================================================
-- SECTION 5: JOINING DEATHS AND VACCINATIONS
-- =====================================================================

-- 18. Cases, tests and vaccinations for each location and date
-- Joins the two tables on location and date.
SELECT 
    cdf.date, 
    cdf.location, 
    cdf.total_cases, 
    cv.total_tests, 
    cv.total_vaccinations
FROM covid_deaths_full AS cdf
INNER JOIN covid_vaccinations AS cv
    ON cdf.date = cv.date
    AND cdf.location = cv.location;


-- 19. Infection percentage vs vaccination percentage by country
-- Compares each country's highest cases and highest total vaccinations
-- as percentages of its population.
SELECT 
    cdf.location, 
    cdf.population, 
    MAX(cdf.total_cases) AS total_cases,
    MAX(cv.total_vaccinations) AS total_vaccinations,
    (MAX(cdf.total_cases) / cdf.population) * 100 AS infection_percentage,
    (MAX(cv.total_vaccinations) / cdf.population) * 100 AS vaccination_percentage
FROM covid_deaths_full AS cdf
JOIN covid_vaccinations AS cv
    ON cdf.location = cv.location
    AND cdf.date = cv.date
WHERE cdf.continent <> ''
AND cdf.population > 0
GROUP BY cdf.location, cdf.population
ORDER BY infection_percentage DESC;


-- 20. Daily new vaccinations and new cases in Australia
-- Joins the deaths and vaccinations tables on location and date.
SELECT DISTINCT 
    cdf.date, 
    cdf.location, 
    cv.new_vaccinations, 
    cdf.new_cases                         
FROM covid_deaths_full AS cdf
JOIN covid_vaccinations AS cv
    ON cdf.location = cv.location
    AND cdf.date = cv.date
WHERE cdf.continent <> ''
AND cdf.population > 0
AND cdf.location = 'Australia'
ORDER BY cdf.date;


-- =====================================================================
-- SECTION 6: WINDOW FUNCTIONS AND CTEs
-- =====================================================================

-- 21. Running total of new vaccinations for Australia
-- SUM() OVER adds each day's new vaccinations to the total so far.
SELECT 
    date, 
    location, 
    new_vaccinations,
    SUM(new_vaccinations) OVER (
        PARTITION BY location 
        ORDER BY date
    ) AS running_total_vaccinations
FROM covid_vaccinations
WHERE location = 'Australia'
ORDER BY date;


-- 22. Rank countries by vaccination percentage
-- RANK() orders countries by total vaccinations as a percentage of
-- population. World/continent rows are excluded.
SELECT 
    cv.location, 
    MAX(cdf.population) AS population,
    MAX(cv.total_vaccinations) AS total_vaccinations,
    (MAX(cv.total_vaccinations) / MAX(cdf.population)) * 100 AS vaccination_percentage,
    RANK() OVER (
        ORDER BY (MAX(cv.total_vaccinations) / MAX(cdf.population)) * 100 DESC
    ) AS vaccination_percentage_rank
FROM covid_vaccinations AS cv
JOIN covid_deaths_full AS cdf
    ON cdf.location = cv.location
    AND cdf.date = cv.date
WHERE cdf.continent <> ''
GROUP BY cv.location
HAVING MAX(cv.total_vaccinations) IS NOT NULL
ORDER BY vaccination_percentage DESC;


-- 23. Countries with a high death rate (fixed cutoff)
-- Death rate here is deaths as a percentage of population. A country is
-- labelled 'Above Average Death' when it is over a fixed 0.15% cutoff.
-- (This is a fixed threshold, not a calculated average. See query 24.)
WITH above_average_deaths AS (
    SELECT 
        location, 
        MAX(total_deaths) AS max_deaths, 
        MAX(population) AS max_pop, 
        (MAX(total_deaths) / MAX(population)) * 100 AS death_rate, 
        CASE 
            WHEN (MAX(total_deaths) / MAX(population)) * 100 > 0.15  
            THEN 'Above Average Death'
            ELSE 'below_average' 
        END AS death_category
    FROM covid_deaths_full
    WHERE continent <> ''
    AND population > 0
    GROUP BY location
)
SELECT * 
FROM above_average_deaths
WHERE death_category = 'Above Average Death'
ORDER BY death_rate DESC;


-- 24. Countries with a death rate above the calculated average
-- The first CTE finds each country's death rate (deaths / population).
-- The second CTE averages those rates, and CROSS JOIN attaches that
-- single average to every country so they can be compared.
WITH country_death_rates AS (
    SELECT 
        location, 
        MAX(total_deaths) AS max_deaths, 
        MAX(population) AS max_pop, 
        (MAX(total_deaths) / MAX(population)) * 100 AS death_rate
    FROM covid_deaths_full 
    WHERE continent <> ''
    AND population > 0
    GROUP BY location 
), 
average_death_rate AS (
    SELECT AVG(death_rate) AS avg_death_rate
    FROM country_death_rates
)
SELECT 
    cdr.location,
    cdr.death_rate,
    adr.avg_death_rate
FROM country_death_rates AS cdr
CROSS JOIN average_death_rate AS adr
WHERE adr.avg_death_rate < cdr.death_rate
ORDER BY cdr.death_rate DESC;


-- 25. Compare each day's new cases with the previous day
-- Uses LAG() to display the previous day's new cases and calculates
-- the difference between the two days, for each country.
SELECT 
    location,
    date,
    new_cases,
    LAG(new_cases) OVER (
        PARTITION BY location 
        ORDER BY date
    ) AS previous_day_cases,
    new_cases - LAG(new_cases) OVER (
        PARTITION BY location 
        ORDER BY date
    ) AS difference_from_previous_day
FROM covid_deaths_full
WHERE continent <> ''
ORDER BY location, date;


-- =====================================================================
-- SECTION 7: DATA CHECKS AND VALIDATION
-- =====================================================================

-- 26. Row counts after loading
SELECT 'covid_deaths_full' AS table_name, COUNT(*) AS row_count FROM covid_deaths_full
UNION ALL
SELECT 'covid_vaccinations', COUNT(*) FROM covid_vaccinations;


-- 27. Duplicate check
-- Each location and date should appear once per table. Expect 0 rows.
SELECT 'covid_deaths_full' AS table_name, location, date, COUNT(*) AS copies
FROM covid_deaths_full
GROUP BY location, date
HAVING COUNT(*) > 1
UNION ALL
SELECT 'covid_vaccinations', location, date, COUNT(*)
FROM covid_vaccinations
GROUP BY location, date
HAVING COUNT(*) > 1;


-- 28. Territories that show 0% infection
-- The deaths CSV records missing values as 0, so these places have a
-- maximum total_cases of 0 in the source data (hence 0.00% infection).
SELECT 
    location, 
    MAX(total_cases) AS max_total_cases
FROM covid_deaths_full
WHERE location IN ('Hong Kong', 'Macao', 'Jersey', 'Gibraltar')
GROUP BY location;


-- 29. Check the covid_risk procedure output
-- Run this to compare with the Power BI risk table. Expected rows:
-- India (Low / Low), Australia (Low / High), China (Low / High).
CALL covid_deaths.covid_risk('Australia,India,China', 2, 1.75);

-- 30. Reconciliation checks against the source data
-- The World row's highest total_cases should be 151,399,480, and the
-- sum of new_cases across country rows should be 150,574,977.
SELECT MAX(total_cases) AS world_total_cases
FROM covid_deaths_full
WHERE location = 'World';

SELECT SUM(new_cases) AS country_new_cases
FROM covid_deaths_full
WHERE continent <> '';
