-- Data Cleaning --
-- global dataset of popular companies and their layoffs from 2020 up to March, 2023 after COVID

select * 
from layoffs;

-- To do tasks
-- 1. Remove duplicates
-- 2. Standardize data
-- 3. Null values or blanks
-- 4. Remove columns if any (caution)

-- mirroring the original table to work on
create table layoffs_stagging
like layoffs;

-- transferring data from main layoffs table to the stagged mirror table
insert into layoffs_stagging
select * 
from layoffs;

-- removing duplicates
select *, 
row_number() over( 
partition by company, industry, total_laid_off, percentage_laid_off, `date`) as row_num
from layoffs_stagging;

with duplicate_cte as
(
select *, 
row_number() over( 
partition by company, industry, location, total_laid_off, percentage_laid_off, `date`, 
stage, country, funds_raised_millions) as row_num
from layoffs_stagging
)
select * from duplicate_cte 
where row_num > 1
;

select *
from layoffs_stagging
where company='casper'
;

-- creating a second stagged table to hold the cleaned dataset for further work
CREATE TABLE `layoffs_stagging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select	*
from layoffs_stagging2;

insert into layoffs_stagging2
select *, 
row_number() over( 
partition by company, industry, location, total_laid_off, percentage_laid_off, `date`, 
stage, country, funds_raised_millions) as row_num
from layoffs_stagging
;

select *
from layoffs_stagging2
where row_num > 1;

delete
from layoffs_stagging2
where row_num > 1;


-- standardizing data

select company, trim(company)
from layoffs_stagging2;

update layoffs_stagging2
set company = trim(company)
;

select *
from layoffs_stagging2
where industry like 'Crypto%';

update layoffs_stagging2
set industry = 'Crypto'
where industry like 'Crypto%';

-- removing an unwanted '.' at the end of a value
select country, trim(trailing '.' from country)
from layoffs_stagging2
where country like 'United Sta%';

-- trimming dataset 
update layoffs_stagging2
set country = trim(trailing '.' from country)
where country like 'United States%'
;

select *
from layoffs_stagging2
;

-- converting date column from string to date datatype format
select `date`, str_to_date(`date`, '%m/%d/%Y')
from layoffs_stagging2;

update layoffs_stagging2
set `date` = str_to_date(`date`, '%m/%d/%Y')
;

ALTER TABLE layoffs_stagging2
modify column `date` date;

-- selecting to avoid nulls in paid offs and laid off; 
select *
from layoffs_stagging2
where total_laid_off is null
and percentage_laid_off is null;

select *
from layoffs_stagging2
where industry is null or industry = '';

select * from layoffs_stagging2
where company like 'Bally%';

select t1.industry, t2.industry
from layoffs_stagging2 t1
join layoffs_stagging2 t2
	ON t1.company = t2.company
where (t1.industry is null or t1.industry = '')
and t2.industry is not null
;

update layoffs_stagging2
set industry = null where industry = '';

update layoffs_stagging2 t1
join layoffs_stagging2 t2
	on t1.company = t2.company
set t1.industry = t2.industry
where (t1.industry is null)
and t2.industry is not null
;

select *
from layoffs_stagging2
where industry is null;

select * 
from layoffs_stagging2
where total_laid_off is null
and percentage_laid_off is null;

delete 
from layoffs_stagging2
where total_laid_off is null
and percentage_laid_off is null;

select *
from layoffs_stagging2
where total_laid_off is not null and percentage_laid_off is not null;

alter table layoffs_stagging2
drop column row_num;

