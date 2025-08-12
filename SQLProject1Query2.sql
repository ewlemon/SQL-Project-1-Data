-- Tables created for Tableau
--

-- 1 Overall global numbers
-- KPI

SELECT SUM(DISTINCT population) AS WorldPopulation, SUM(new_cases) AS TotalCases, SUM(cast(new_deaths AS int)) AS TotalDeaths, (SUM(new_cases)/SUM(DISTINCT population))*100 AS InfectionPercentage, (SUM(cast(new_deaths AS int))/SUM(new_cases))*100 AS DeathPercentage
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY SUM(new_cases);

-- 2 Total cases, deaths, and death percentage per day
-- Line Graph

SELECT date, SUM(new_cases) AS TotalCases, SUM(cast(new_deaths AS int)) AS TotalDeaths, (SUM(cast(new_deaths AS int))/SUM(new_cases))*100 AS DeathPercentage
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY date, SUM(new_cases);

-- 3 Countries with the highest death count and infection rate per population
-- Map

SELECT location, population, MAX(CAST(total_deaths AS int)) AS TotalDeathCount, max(total_cases) AS HighestInfectionCount, MAX((total_deaths/population)*100) AS DeathRatePercentage, MAX((total_cases/population)*100) AS InfectionRatePercentage
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY TotalDeathCount DESC;

-- 4 Number vaccinated with rolling total and percent vaccinated
-- Drill down bar chart

WITH PopulationsVsVaccination (continent, location, date, population, NewVaccinations, RollingTotal) AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations AS int)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingTotal
FROM [SQL Project 1].dbo.CovidDeaths AS dea
JOIN [SQL Project 1].dbo.CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL AND vac.new_vaccinations IS NOT NULL AND vac.new_vaccinations != 0
)
SELECT * , (RollingTotal/Population) *100 AS RollingPercentageVaccinated
FROM PopulationsVsVaccination
ORDER BY location;

-- 5 Which country had the highest infections per day?
-- Line graph additions

WITH MaxInfectionsPerDate AS
(
SELECT date, MAX(new_cases) AS HighestInfections
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
)

SELECT i.date AS Date, i.HighestInfections, c.location AS Location
FROM MaxInfectionsPerDate AS i
JOIN [SQL Project 1].dbo.CovidDeaths AS c
	ON i.date = c.date AND i.HighestInfections = c.new_cases
WHERE c.continent IS NOT NULL
ORDER BY i.date;

-- 6 Which country had the highest deaths per day?
-- Line graph additions

WITH MaxDeathsPerDate AS
(
SELECT date, MAX(new_deaths) AS HighestDeaths
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
)

SELECT m.date AS Date, m.HighestDeaths, c.location AS Location
FROM MaxDeathsPerDate AS m
JOIN [SQL Project 1].dbo.CovidDeaths AS c
	ON m.date = c.date AND m.HighestDeaths = c.new_deaths
WHERE c.continent IS NOT NULL
ORDER BY m.date;