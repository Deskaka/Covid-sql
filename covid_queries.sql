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
--   * Run the setup section once. Re-running the LOAD statements will
--     insert duplicate rows (TRUNCATE TABLE first if you need to reload).
-- =====================================================================

CREATE TABLE covid_deaths_full (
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

USE covid_deaths;

SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE 'C:/Users/Rishi/Downloads/CovidDeaths.csv'
INTO TABLE covid_deaths_full
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/Rishi/Downloads/CovidVaccinations.csv'
INTO TABLE covid_vaccinations
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    iso_code,
    continent,
    location,
    @date,
    new_tests,
    total_tests,
    total_tests_per_thousand,
    new_tests_per_thousand,
    new_tests_smoothed,
    new_tests_smoothed_per_thousand,
    positive_rate,
    tests_per_case,
    tests_units,
    total_vaccinations,
    people_vaccinated,
    people_fully_vaccinated,
    new_vaccinations,
    new_vaccinations_smoothed,
    total_vaccinations_per_hundred,
    people_vaccinated_per_hundred,
    people_fully_vaccinated_per_hundred,
    new_vaccinations_smoothed_per_million,
    stringency_index,
    population_density,
    median_age,
    aged_65_older,
    aged_70_older,
    gdp_per_capita,
    extreme_poverty,
    cardiovasc_death_rate,
    diabetes_prevalence,
    female_smokers,
    male_smokers,
    handwashing_facilities,
    hospital_beds_per_thousand,
    life_expectancy,
    human_development_index
)
SET date = STR_TO_DATE(@date, '%d/%m/%Y');

SELECT 
    location,
    MAX(total_cases) AS highest_total_cases
FROM covid_deaths_full
WHERE continent <> ''
GROUP BY location
ORDER BY highest_total_cases DESC;

SELECT date, location, MAX(new_cases) AS highest_new_cases
FROM covid_deaths_full
WHERE location = 'China'
GROUP BY location, date
ORDER BY highest_new_cases DESC;

SELECT MIN(date) AS first_date,
MAX(date) AS last_date
FROM covid_deaths_full;

-- 1. Calculate death percentage for each location by date
SELECT DISTINCT date, location, total_deaths, total_cases, 
(total_deaths / total_cases) * 100 AS death_percentage
FROM covid_deaths_full
WHERE total_cases > 0
ORDER BY location, date;


-- 2. Calculate world death percentage by date
SELECT DISTINCT date, total_cases, total_deaths,
(total_deaths / total_cases) * 100 AS world_death_percentage
FROM covid_deaths_full
WHERE location = 'World'
AND total_cases > 0
ORDER BY date;


-- 3. Calculate world infection percentage by date
SELECT DISTINCT date, total_cases, population,
(total_cases / population) * 100 AS world_infection_percentage
FROM covid_deaths_full
WHERE location = 'World'
AND total_cases > 0
AND population > 0
ORDER BY date;


-- 4. View daily COVID cases and deaths in Australia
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


-- 5. View world total cases and deaths by date
-- Shows the world COVID totals for each date, with the most recent dates first.
SELECT 
    date, 
    location, 
    total_cases AS world_cases, 
    total_deaths AS world_deaths
FROM covid_deaths_full
WHERE location = 'World'
ORDER BY date DESC;


-- 6. Countries by infection percentage
SELECT location, population, 
MAX(total_cases) AS total_cases,
(MAX(total_cases)/population) * 100 AS infection_percentage
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location, population
ORDER BY infection_percentage DESC
;


-- 7. Find the highest death count for each country
-- Shows the maximum recorded total deaths for each country, excluding world/continent rows.
SELECT 
    location, 
    MAX(total_deaths) AS highest_death_count
FROM covid_deaths_full
WHERE continent <> ''
GROUP BY location
ORDER BY highest_death_count DESC;


-- 8. Identify countries where more than 10% of the population was infected
-- Uses CASE to label countries as YES or NO depending on whether infection percentage exceeded 10%.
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


-- 9. Calculate the case fatality rate for each country
-- Shows each country's highest total deaths as a percentage of its
-- highest total cases (deaths / cases, not deaths / population).
SELECT 
    location, 
    MAX(total_cases) AS total_amount_cases, 
    MAX(total_deaths) AS highest_total_deaths, 
    (MAX(total_deaths) / MAX(total_cases)) * 100 AS case_fatality_rate_percent
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location
ORDER BY case_fatality_rate_percent DESC;

-- 10. Countries with higher infection rate than global avg
SELECT location, 
MAX(total_cases) AS total_cases, population,
(MAX(total_cases) / population) * 100 AS country_infection_rate,
    (SELECT (MAX(total_cases) / MAX(population)) * 100
        FROM covid_deaths_full
        WHERE location = 'World'
    ) AS global_avg
FROM covid_deaths_full
WHERE continent <> ''
AND population > 0
GROUP BY location, population
HAVING country_infection_rate > global_avg
ORDER BY country_infection_rate DESC;

-- 11. Countries have less cases than AUS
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

-- 12. Countries with a higher infection rate than India and China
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


-- 13. Stored procedure to return COVID statistics for a selected country
-- Returns daily cases and deaths for any country provided by the user.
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



-- 14. Stored procedure to classify COVID risk by country
-- Returns infection and death rates for one or more selected countries and classifies
-- them as High or Low based on user-defined infection and death thresholds.

-- If infection percentage is greater than infection_limit, infection_category = 'High Infection'
-- Otherwise = 'Low Infection'
-- If death percentage is greater than death_limit, death_category = 'High Death Rate'
-- Otherwise = 'Low Death Rate'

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



SELECT * FROM covid_deaths_full;
SELECT * FROM covid_vaccinations;

-- 15
SELECT cdf.date, cdf.location, cdf.total_cases, cv.total_tests, cv.total_vaccinations
FROM covid_deaths_full AS cdf
INNER JOIN covid_vaccinations AS cv
	ON cdf.date = cv.date
    AND cdf.location = cv.location;
    
-- 16
SELECT cdf.location, cdf.population, MAX(cdf.total_cases) AS total_cases,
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

-- 17. Compare daily new vaccinations and new COVID cases in Australia
-- Joins the COVID deaths and vaccination tables using country code and date.
SELECT DISTINCT cdf.date, cdf.location, cv.new_vaccinations, cdf.new_cases                         
FROM covid_deaths_full AS cdf
JOIN covid_vaccinations AS cv
	ON cdf.location = cv.location
   AND cdf.date = cv.date
WHERE cdf.continent <> ''
  AND cdf.population > 0
  AND cdf.location = 'Australia'
ORDER BY cdf.date;

-- 18. Calculate the running total of new vaccinations for Australia
SELECT date, location, new_vaccinations,
SUM(new_vaccinations) OVER (PARTITION BY location ORDER BY date)
AS running_total_vaccinations
FROM covid_vaccinations
WHERE location = 'Australia'
ORDER BY date;

-- 19.
SELECT cv.location, 
MAX(cdf.population) AS population,
MAX(cv.total_vaccinations) AS total_vaccinations,
(MAX(cv.total_vaccinations)/MAX(cdf.population)) * 100 AS vaccination_percentage,
 RANK() OVER (ORDER BY (MAX(cv.total_vaccinations) / MAX(cdf.population)) * 100 DESC
    ) AS vaccination_percentage_rank
FROM covid_vaccinations AS cv
JOIN covid_deaths_full AS cdf
	ON cdf.location = cv.location
    AND cdf.date = cv.date
    WHERE cdf.continent <> ''
GROUP BY cv.location
ORDER BY vaccination_percentage DESC;

-- 20. Compare todays cases with yesterdays
SELECT * FROM covid_vaccinations;

-- 21. Countries with a high death rate (fixed cutoff)
-- Labels a country 'Above Average Death' when deaths as a percentage of
-- population exceed a fixed 0.15% cutoff. This is not a calculated
-- average. The true average is calculated in the next query.
WITH above_average_deaths AS (
SELECT location, MAX(total_deaths) AS max_deaths, MAX(population) AS max_pop, 
(MAX(total_deaths)/MAX(population)) * 100 AS death_rate, 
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

SELECT * FROM above_average_deaths
WHERE death_category = 'Above Average Death'
ORDER BY death_rate DESC;





-- 22.
WITH country_death_rates AS (
SELECT location, 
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

SELECT cdr.location,
cdr.death_rate,
adr.avg_death_rate
FROM country_death_rates AS cdr
CROSS JOIN average_death_rate AS adr
WHERE adr.avg_death_rate < cdr.death_rate
ORDER BY cdr.death_rate DESC;

-- 21. Compare daily new cases with the previous day
-- Uses LAG() to display the previous day's new cases
-- and calculate the difference between the two days.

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

SELECT location, MAX(total_cases) FROM covid_deaths_full
WHERE location IN ('Hong Kong', 'Macao', 'Jersey') GROUP BY location;

   CALL covid_deaths.covid_risk('Australia,India,China', 2, 1.75);

