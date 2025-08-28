-- Exploratory Data Analysis

select *
from layoffs_stagging2;

select max(total_laid_off), max(percentage_laid_off) 
from layoffs_stagging2;

select * 
from layoffs_stagging2
where percentage_laid_off = 1
order by funds_raised_millions desc;

-- which companies laid off the most
select company, sum(total_laid_off) 
from layoffs_stagging2
group by company
order by 2 desc;

-- within which duration did the layoffs occur 
select min(`date`), max(`date`)
from layoffs_stagging2;

-- which industries got hit most
select industry, sum(total_laid_off) 
from layoffs_stagging2
group by industry
order by 2 desc;

-- which countries had most layoffs
select country, sum(total_laid_off) 
from layoffs_stagging2
group by country
order by 2 desc;

-- layoffs according to years
select year(`date`), sum(total_laid_off) 
from layoffs_stagging2
group by year(`date`)
order by 1 desc;

-- layoffs per stage
select stage, sum(total_laid_off) 
from layoffs_stagging2
group by stage
order by 2 desc;

select company, sum(percentage_laid_off) 
from layoffs_stagging2
group by company
order by 2 desc;

-- overall total laid offs per month in every year	
select substring(`date`,1,7) as `MONTH`, sum(total_laid_off)
from layoffs_stagging2
WHERE substring(`date`,1,7) IS NOT NULL
group by `MONTH`
order by `MONTH` asc;

-- rolling total laid off for each month in a year
with rolling_total as 
(
	select substring(`date`,1,7) as `MONTH`, sum(total_laid_off) AS total_off
	from layoffs_stagging2
	WHERE substring(`date`,1,7) IS NOT NULL
	group by `MONTH`
	order by 1 asc
)
select `MONTH`, total_off,
sum(total_off) over (order by `MONTH`) AS Rolling_Total
from rolling_total;


select company, year(`date`) as years, sum(total_laid_off) as total_off
from layoffs_stagging2
group by company, years
order by total_off asc;

-- ranking which years had most layoffs
with Company_Year(company, years, total_laid_off) as
(
select company, year(`date`), sum(total_laid_off)
from layoffs_stagging2
group by company, year(`date`)
), Company_Year_Rank AS
(select *, 
dense_rank() over (partition by years order by total_laid_off desc) as ranking
from Company_Year
where years is not null
)
select * from Company_Year_Rank
where ranking <= 5;









