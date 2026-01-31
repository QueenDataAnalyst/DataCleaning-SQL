# Data Cleaning
#Introduction:
# The dataset contain the number of individuals layoff around the world in 2020-2023
# Step 1
--- View the dataset 
#Step 2
--- Remove Duplicates
# Step 3
--- Standardize The Data
# Step 4
--- Null Values or Blank Values
# Step 5
--- Remove Any Columns ( create a duplicate dataset from the original dataset, avoid working from the original dataset)

CREATE TABLE Layoffs_staging 
LIKE layoffs;

Select *
From layoffs_staging;

INSERT Layoffs_staging
SELECT*
FROM Layoffs;

#Step 2
--- Remove Duplicates
   # Identifing duplicate 
   #create a unique row id to identify duplicate

SELECT *,
ROW_NUMBER() OVER (PARTITION BY company,location,industry, total_laid_off,percentage_laid_off, `date`, stage, country, funds_raised_millions) 
AS row_num
From layoffs_staging;

WITH Duplicate_cte AS 
(
SELECT *,
ROW_NUMBER() OVER (PARTITION BY company,location,industry, total_laid_off,percentage_laid_off, `date`, stage, country, funds_raised_millions) 
AS row_num
From layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num >1;

# Confirming duplicate

SELECT *
FROM Layoffs_staging
WHERE Company = 'Oda';

SELECT *
FROM Layoffs_staging
WHERE Company = 'Casper';

# Deleting Duplication
# Creating another table and deleting the duplicate ( layoffs_staging2)

CREATE TABLE `Layoffs_staging2` (
`company` text, 
`location` text ,
`industry` text,
`total_laid_off` int DEFAULT NULL,
`percentage_laid_off` text,
`date` text, 
`stage` text ,
`country` text, 
`funds_raised_millions` int DEFAULT NULL,
`row_num` INT
)ENGINE =InnoDB DEFAULT CHARSET= utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

SELECT*
FROM Layoffs_staging2;

INSERT INTO Layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (PARTITION BY company,location,industry, total_laid_off,percentage_laid_off, `date`, stage, country, funds_raised_millions) 
AS row_num
From layoffs_staging;

#This is to view the column to delete 

SELECT*
FROM Layoffs_staging2
WHERE row_num >1;

# Deleting the selected colums

DELETE
FROM Layoffs_staging2
WHERE row_num >1;

# confirm if duplicate was deleted

SELECT*
FROM Layoffs_staging2
WHERE row_num >1;

# Step 3
--- Standardizing The Data ( Fixing found issues )

SELECT company,trim(Company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

# Found duplicate, industry colum , inconsistency in industry name ' Crypto' . Updating data 

SELECT *
FROM Layoffs_staging2
WHERE industry LIKE 'Crypto%';----

UPDATE Layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

# checking country for duplicate and wrong spelling 

SELECT DISTINCT Country
FROM layoffs_staging2
ORDER BY 1;

# Found error in the country ' United State.' , where there is a '.' in front of the word.This code takes the '.' in front of the word out. 

SELECT DISTINCT Country,TRIM( TRAILING '.' FROM Country)
FROM layoffs_staging2
ORDER BY 1;

#updating the dataset 

UPDATE layoffs_staging2
SET Country=TRIM( TRAILING '.' FROM Country)
WHERE Country LIKE 'United States%';

SELECT *
FROM Layoffs_staging2;

# changing the date column to 'date' from 'text'

SELECT `date`,
STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

#updating the dataset

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE (`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

# Step 4
--- Null Values or Blank Values

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';

SELECT *
FROM layoffs_staging2
WHERE Company = 'Airbnb';

#updating the null or blank industry column 

SELECT*
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

SELECT t1.industry, t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

# Updating dataset

UPDATE layoffs_staging2
SET industry = null
WHERE industry = '';

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

# Step 5
--- Remove Any Columns
# Remove Column with where total_laid_off IS NULL and percentage_laid_off IS NULL.

DELETE 
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

# Dropping a row off the table

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;












































































































































































































































































































































































































































































































































