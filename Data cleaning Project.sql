SELECT * FROM layoffs.layoffs;

CREATE TABLE layoff_staging
LIKE layoffs;

INSERT INTO layoff_staging
SELECT * FROM layoffs;

SELECT * FROM layoff_staging;

-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways

-- 1. Duplicates Removing.
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, 
total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) AS row_num
FROM layoff_staging;

WITH duplicate_cte AS(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, 
total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) AS row_num1
FROM layoff_staging
) 
SELECT * 
FROM duplicate_cte
WHERE row_num1 > 1;

WITH DELETE_CTE AS(
SELECT *
FROM(
	SELECT *,
	ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, 
	total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
	) AS row_num
	FROM layoff_staging
) duplicates
WHERE row_num > 1
)
DELETE 
FROM DELETE_CTE;

ALTER TABLE layoff_staging 
ADD row_num INT;

CREATE TABLE `layoff_staging2` (
`company` text,
`location`text,
`industry`text,
`total_laid_off` INT,
`percentage_laid_off` text,
`date` text,
`stage`text,
`country` text,
`funds_raised_millions` int,
row_num INT
);

INSERT INTO `layoff_staging2`
(`company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
`row_num`)
SELECT `company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		layoff_staging;
        
DELETE FROM layoff_staging2
WHERE row_num > 1;


-- 2. Standardizing

SELECT * FROM layoff_staging2;

SELECT company, TRIM(company)
FROM layoff_staging2;

UPDATE layoff_staging2
SET company = TRIM(company);

SELECT DISTINCT industry
FROM layoff_staging2
ORDER BY 1;

UPDATE layoff_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%'; 

UPDATE layoff_staging2
SET country = TRIM(TRAILING '.' FROM  country)
WHERE country LIKE 'United States%';

SELECT `date`,
STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoff_staging2;

UPDATE layoff_staging2
SET date = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoff_staging2
MODIFY COLUMN `date` DATE;

-- 3. Removing Blank and NULL.

SELECT * 
FROM layoff_staging2
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL;

DELETE FROM layoff_staging2
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL;

UPDATE layoff_staging2
SET industry = NULL 
WHERE industry = '';

SELECT * 
FROM layoff_staging2
WHERE industry IS NULL OR industry = '';


SELECT t1.industry , t2.industry
FROM layoff_staging2 t1
JOIN layoff_staging2 T2
ON t1.company = t2.company
WHERE t1.industry IS NULL 
AND t2.industry IS NOT NULL;

UPDATE layoff_staging2 t1
JOIN layoff_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL 
AND t2.industry IS NOT NULL;

SELECT * FROM layoff_staging2;

-- 4.Removing Extra columns.

ALTER TABLE layoff_staging2
DROP COLUMN row_num;

SELECT * FROM layoff_staging2;










