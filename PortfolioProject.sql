
select * from [dbo].[CovidDeaths]
select * from [dbo].[CovidVaccination]


select [location], [date],[total_cases],  [new_cases], [total_deaths], [population]
from [CovidDeaths] order by 1,2

--looking at total cases vs total deaths


--Looking at total cases vs total Deaths
--Shows Liklihood of dying if you contract covid in your country
select [location], [date],[total_cases], [total_deaths], ([total_deaths] / [total_cases])*100 as DeathPercentage
from [CovidDeaths] 
where location like '%states%'
order by 1,2

--Looking at total cases vs Population
--shows what percentage of population got covid
select [location], [date],[total_cases], population, ([total_cases]/population)*100 as PercentPopulationInfected
from [CovidDeaths] 
--where location like '%states%'
order by 1,2

--Looking at countries with highest infection rate compared to population
select [location],population,Max([total_cases]) as HighestInfectionCount, MAx(([total_cases]/population))*100 as PercentPopulationInfected
from [CovidDeaths] 
--where location like '%states%'
Group by [location], population
order by PercentPopulationInfected desc

--showing countries with highest death count per Population
select [location],Max(Cast([total_deaths] as int)) as TotalDeathCount
from [CovidDeaths] 
where continent is not null
Group by [location]
order by TotalDeathCount desc

--Let's break things down by continent
select continent,Max(Cast([total_deaths] as int)) as TotalDeathCount
from [CovidDeaths] 
where continent is not null
Group by continent
order by TotalDeathCount desc




--Global numbers
select  [date],sum([new_cases]) as [total_cases], Sum(Cast(new_deaths as int)) as [total_deaths],
(Sum(new_deaths) / sum([new_cases]))*100 as DeathPercentage
from [CovidDeaths] 
where continent is not null
group by [date]
order by 1,2


With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
From CovidDeaths dea
Join CovidVaccination vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 
--order by 2,3
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac



-- Using Temp Table to perform Calculation on Partition By in previous query

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
From CovidDeaths dea
Join CovidVaccination vac
	On dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null 
--order by 2,3

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated




-- Creating View to store data for later visualizations

Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
From CovidDeaths dea
Join CovidVaccination vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 


