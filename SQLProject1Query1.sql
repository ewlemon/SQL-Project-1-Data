-- Double check tables to make sure imports worked
--

SELECT *
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;

SELECT *
FROM [SQL Project 1].dbo.CovidVaccinations
ORDER BY location, date;

-- Select data that we are going to be using
--

SELECT location, date, total_cases, new_cases, total_deaths,population
FROM [SQL Project 1].dbo.CovidDeaths
ORDER BY location, date;


-- Total cases vs total deaths
-- Shows the likelihood of dying from Covid during the first year and 4 months of pandemic

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM [SQL Project 1].dbo.CovidDeaths
WHERE location = 'United States'
ORDER BY location, date;

-- Total cases vs population
-- Shows percentage of population that contracted Covid during the first year and 4 months of pandemic

SELECT location, date, population,total_cases, (total_cases/population)*100 AS CasePercentage
FROM [SQL Project 1].dbo.CovidDeaths
ORDER BY location, date;

-- Countries with highest infection rate compared to population
--

SELECT location, population, max(total_cases) AS HighestInfectionCount, MAX((total_cases/population)*100) AS InfectionRatePercentage
FROM [SQL Project 1].dbo.CovidDeaths
GROUP BY location, population
ORDER BY InfectionRatePercentage DESC;

-- Showing countries with the highest death count per population
-- Added the WHERE clause to take out the locations that had location set to continent since all of those had NULL values in continent column

SELECT location, MAX(CAST(total_deaths AS int)) AS TotalDeathCount, max(total_cases) AS HighestInfectionCount, MAX((total_deaths/population)*100) AS DeathRatePercentage, MAX((total_deaths/total_cases)*100) AS DeathsPerCase
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- Showing continent with the highest death count per population
-- Filtering ON NULL continents to see total per continent

SELECT location, MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- Showing continent with the highest death count per population
-- For drill down

SELECT continent, MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- Global Numbers
-- 

SELECT date, SUM(new_cases) AS TotalCases, SUM(cast(new_deaths AS int)) AS TotalDeaths, (SUM(cast(new_deaths AS int))/SUM(new_cases))*100 AS DeathPercentage
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY date, SUM(new_cases);

-- Overall Global Numbers
-- 

SELECT SUM(new_cases) AS TotalCases, SUM(cast(new_deaths AS int)) AS TotalDeaths, (SUM(cast(new_deaths AS int))/SUM(new_cases))*100 AS DeathPercentage
FROM [SQL Project 1].dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY SUM(new_cases);

-- Joining both tables
-- Looking at total population vs vaccination

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
FROM [SQL Project 1].dbo.CovidDeaths AS dea
JOIN [SQL Project 1].dbo.CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL AND vac.new_vaccinations IS NOT NULL
ORDER BY dea.location, dea.date;

-- Joining both tables
-- Rolling count of people vaccinated per country

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations AS int)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingTotal
FROM [SQL Project 1].dbo.CovidDeaths AS dea
JOIN [SQL Project 1].dbo.CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL AND vac.new_vaccinations IS NOT NULL
ORDER BY dea.location, dea.date;

-- Joining both tables
-- CTE to find rolling number of people vaccinated

WITH PopulationsVsVaccination (continent, location, date, population, NewVaccinations, RollingTotal) AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations AS int)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingTotal
FROM [SQL Project 1].dbo.CovidDeaths AS dea
JOIN [SQL Project 1].dbo.CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL AND vac.new_vaccinations IS NOT NULL
)
SELECT * , (RollingTotal/Population) *100 AS RollingPercentageVaccinated
FROM PopulationsVsVaccination
ORDER BY location;

-- Creating view to store data for later
-- Stored view is RollingVaccinatedNumbers

Create View RollingVaccinatedNumbers AS
WITH PopulationsVsVaccination (continent, location, date, population, NewVaccinations, RollingTotal) AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(cast(vac.new_vaccinations AS int)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingTotal
FROM [SQL Project 1].dbo.CovidDeaths AS dea
JOIN [SQL Project 1].dbo.CovidVaccinations AS vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL AND vac.new_vaccinations IS NOT NULL
)
SELECT * , (RollingTotal/Population) *100 AS RollingPercentageVaccinated
FROM PopulationsVsVaccination;

SELECT *
FROM RollingVaccinatedNumbers
ORDER BY location;