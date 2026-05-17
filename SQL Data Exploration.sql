CREATE DATABASE PortfolioProject;
USE PortfolioProject;
-- Used PortfolioProject
SELECT COUNT(*) FROM coviddeaths;
SELECT COUNT(*) FROM covidvaccinations;
-- Each Table has 85171 rows
SELECT *
FROM coviddeaths
ORDER BY location, date
LIMIT 10;

SELECT
    location,
    date,
    population,
    total_cases,
    (CAST(total_cases AS DECIMAL(10,2)) /
     CAST(population AS DECIMAL(10,2))) * 100 AS PercentPopulationInfected
FROM coviddeaths
ORDER BY location, date;

SELECT
    location,
    population,
    MAX(CAST(total_cases AS DECIMAL(10,2))) AS HighestInfectionCount,
    MAX(
        (CAST(total_cases AS DECIMAL(10,2)) /
         CAST(population AS DECIMAL(10,2)))
    ) * 100 AS PercentPopulationInfected
FROM coviddeaths
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

SELECT
    location,
    MAX(CAST(total_deaths AS UNSIGNED)) AS TotalDeathCount
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;
-- United States

SELECT
    continent,
    MAX(CAST(total_deaths AS UNSIGNED)) AS TotalDeathCount
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;
-- North America

SELECT
    SUM(CAST(new_cases AS DECIMAL(10,2))) AS total_cases,
    SUM(CAST(new_deaths AS DECIMAL(10,2))) AS total_deaths,
    (SUM(CAST(new_deaths AS DECIMAL(10,2))) /
     SUM(CAST(new_cases AS DECIMAL(10,2)))) * 100 AS DeathPercentage
FROM coviddeaths
WHERE continent IS NOT NULL;

SELECT *
FROM coviddeaths dea
JOIN covidvaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
LIMIT 10;

SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS DECIMAL(20,2)))
    OVER (
        PARTITION BY dea.location
        ORDER BY dea.date
    ) AS RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY dea.location, dea.date;

WITH PopvsVac AS
(
    SELECT
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS DECIMAL(20,2)))
        OVER (
            PARTITION BY dea.location
            ORDER BY dea.date
        ) AS RollingPeopleVaccinated
    FROM coviddeaths dea
    JOIN covidvaccinations vac
        ON dea.location = vac.location
       AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT
    *,
    (RollingPeopleVaccinated / CAST(population AS DECIMAL(20,2))) * 100 AS PercentPopulationVaccinated
FROM PopvsVac;

DROP TABLE IF EXISTS PercentPopulationVaccinated;

CREATE TABLE PercentPopulationVaccinated
(
    continent TEXT,
    location TEXT,
    date TEXT,
    population TEXT,
    new_vaccinations TEXT,
    RollingPeopleVaccinated DECIMAL(20,2)
);

INSERT INTO PercentPopulationVaccinated
SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS DECIMAL(20,2)))
    OVER (
        PARTITION BY dea.location
        ORDER BY dea.date
    ) AS RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT
    *,
    (RollingPeopleVaccinated / CAST(population AS DECIMAL(20,2))) * 100 AS PercentPopulationVaccinated
FROM PercentPopulationVaccinated;

CREATE OR REPLACE VIEW PercentPopulationVaccinatedView AS
SELECT
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS DECIMAL(20,2)))
    OVER (
        PARTITION BY dea.location
        ORDER BY dea.date
    ) AS RollingPeopleVaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *
FROM PercentPopulationVaccinatedView
LIMIT 10;

-- Export 1
SELECT
    SUM(CAST(new_cases AS DECIMAL(10,2))) AS total_cases,
    SUM(CAST(new_deaths AS DECIMAL(10,2))) AS total_deaths,
    (SUM(CAST(new_deaths AS DECIMAL(10,2))) /
     SUM(CAST(new_cases AS DECIMAL(10,2)))) * 100 AS DeathPercentage
FROM coviddeaths
WHERE continent IS NOT NULL;

-- Export 2
SELECT
    continent,
    MAX(CAST(total_deaths AS UNSIGNED)) AS TotalDeathCount
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- Export 3
SELECT
    location,
    population,
    MAX(CAST(total_cases AS DECIMAL(10,2))) AS HighestInfectionCount,
    MAX(
        (CAST(total_cases AS DECIMAL(10,2)) /
         CAST(population AS DECIMAL(10,2)))
    ) * 100 AS PercentPopulationInfected
FROM coviddeaths
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

-- Export 4
SELECT *
FROM PercentPopulationVaccinatedView;

-- Export 4 AS Expected Locations
SELECT *
FROM PercentPopulationVaccinatedView
WHERE location IN ('United States', 'India', 'Brazil', 'Canada')
ORDER BY location, date;