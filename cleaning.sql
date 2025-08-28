CREATE DATABASE `Data_cleaning_project`;
USE `Data_cleaning_project` ;

DROP DATABASE IF EXISTS `Data_cleaning_project`;

SELECT *
FROM data_cleaning_project.housing;

-- date formatting

SELECT 
  SaleDate, 
  STR_TO_DATE(SaleDate, '%M %e, %Y') AS ConvertedDate
FROM 
  data_cleaning_project.housing;
  
ALTER TABLE data_cleaning_project.housing
ADD COLUMN SaleDate_Formatted DATE;

ALTER TABLE data_cleaning_project.housing
DROP COLUMN SaleDate_Formatted;

SHOW COLUMNS FROM housing LIKE 'SaleDate';

ALTER TABLE data_cleaning_project.housing
ADD COLUMN SaleDate_Formatted DATE;

UPDATE data_cleaning_project.housing
SET SaleDate_Formatted = STR_TO_DATE(SaleDate, '%M %e, %Y')
WHERE SaleDate LIKE '%,%';  -- Only convert rows still in text format

SELECT SaleDate, SaleDate_Formatted
FROM data_cleaning_project.housing
LIMIT 10;

UPDATE data_cleaning_project.housing
SET SaleDate_Formatted = CASE
  WHEN SaleDate LIKE '%,%' THEN STR_TO_DATE(SaleDate, '%M %e, %Y')  -- original text format with comma
  ELSE SaleDate  -- already in 'YYYY-MM-DD' format
END;

ALTER TABLE data_cleaning_project.housing
DROP COLUMN SaleDate;

ALTER TABLE data_cleaning_project.housing
CHANGE COLUMN SaleDate_Formatted SaleDate DATE;

-- Adress formatting

SELECT PropertyAddress,ParcelID
FROM housing
WHERE PropertyAddress IS NULL OR PropertyAddress = '';

SHOW COLUMNS 
FROM data_cleaning_project.housing;



-- column name changing 

SELECT ï»¿UniqueID
FROM data_cleaning_project.housing;

ALTER TABLE data_cleaning_project.housing
CHANGE COLUMN `ï»¿UniqueID` `UniqeID` VARCHAR(5);

-- address formating, cleaning

SELECT *
FROM data_cleaning_project.housing a
JOIN data_cleaning_project.housing b
  ON a.ParcelID = b.ParcelID
  AND a.`UniqeID` <> b.`UniqeID`;

SELECT 
  a.ParcelID, 
  a.PropertyAddress, 
  b.ParcelID, 
  b.PropertyAddress, 
  IFNULL(NULLIF(TRIM(a.PropertyAddress), ''), b.PropertyAddress) AS Address
FROM data_cleaning_project.housing a
JOIN data_cleaning_project.housing b
  ON a.ParcelID = b.ParcelID
  AND a.`UniqeID` <> b.`UniqeID`
WHERE a.PropertyAddress IS NULL OR TRIM(a.PropertyAddress) = '';

UPDATE data_cleaning_project.housing a
JOIN data_cleaning_project.housing b
  ON a.ParcelID = b.ParcelID
  AND a.`UniqeID` <> b.`UniqeID`
SET a.PropertyAddress = b.PropertyAddress
WHERE (a.PropertyAddress IS NULL OR TRIM(a.PropertyAddress) = '')
  AND b.PropertyAddress IS NOT NULL
  AND TRIM(b.PropertyAddress) != '';
  
  SELECT COUNT(*) FROM housing;
  
  SELECT COUNT(*) 
FROM housing
WHERE PropertyAddress IS NULL OR TRIM(PropertyAddress) = '';

SELECT PropertyAddress
FROM data_cleaning_project.housing;

SELECT 
  SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1) AS Address
FROM data_cleaning_project.housing
WHERE LOCATE(',', PropertyAddress) > 0;


SELECT 
  SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1) AS AddressPart1,
  SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1) AS AddressPart2
FROM data_cleaning_project.housing
WHERE LOCATE(',', PropertyAddress) > 0;


ALTER TABLE data_cleaning_project.housing
ADD COLUMN PropertyStreet VARCHAR(255);

ALTER TABLE data_cleaning_project.housing
ADD COLUMN PropertyCity VARCHAR(255);


UPDATE data_cleaning_project.housing
SET PropertyStreet = SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1)
WHERE LOCATE(',', PropertyAddress) > 0;


UPDATE data_cleaning_project.housing
SET PropertyCity = SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1)
WHERE LOCATE(',', PropertyAddress) > 0;

SELECT OwnerAddress
FROM data_cleaning_project.housing

SELECT
  TRIM(SUBSTRING_INDEX(OwnerAddress, ',', 1)) AS AddressLine,
  TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1)) AS City,
  TRIM(SUBSTRING_INDEX(OwnerAddress, ',', -1)) AS State
FROM data_cleaning_project.housing;

ALTER TABLE data_cleaning_project.housing
ADD COLUMN OwnerStreet VARCHAR(255),
ADD COLUMN OwnerCity VARCHAR(255),
ADD COLUMN OwnerState VARCHAR(255);

UPDATE data_cleaning_project.housing
SET 
  OwnerStreet = TRIM(SUBSTRING_INDEX(OwnerAddress, ',', 1)),
  OwnerCity = TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1)),
  OwnerState = TRIM(SUBSTRING_INDEX(OwnerAddress, ',', -1))
WHERE OwnerAddress LIKE '%,%,%';

-- Formating Sold as vacant column

SELECT distinct(SoldAsVacant), Count(SoldAsVacant)
FROM housing
GROUP BY SoldAsVacant
ORDER BY 2


SELECT SoldASVacant
, CASE 
WHEN SoldASVacant ='Y' THEN 'Yes'
WHEN SoldASVacant ='N' THEN 'No'
ELSE SoldASVacant
END
FROM housing

UPDATE data_cleaning_project.housing
SET SoldAsVacant = CASE 
WHEN SoldASVacant ='Y' THEN 'Yes'
WHEN SoldASVacant ='N' THEN 'No'
ELSE SoldASVacant
END;


-- Remove duplicates

SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY ParcelID,
                        PropertyAddress,
                        SalePrice,
                        SaleDate,
                        LegalReference
           ORDER BY UniqeID
       ) AS row_num
FROM housing
ORDER BY ParcelID;

WITH RowNumCTE AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
            ORDER BY UniqeID
        ) AS row_num
    FROM housing
)

SELECT * 
FROM RowNUMCTE
WHERE row_num > 1
ORDER BY PropertyAddress


DELETE FROM housing
WHERE UniqeID IN (
    SELECT UniqeID FROM (
        SELECT UniqeID,
               ROW_NUMBER() OVER (
                   PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
                   ORDER BY UniqeID
               ) AS row_num
        FROM housing
    ) AS subquery
    WHERE row_num > 1
);

-- delete unused columns

SELECT *
FROM data_cleaning_project.housing;

ALTER TABLE data_cleaning_project.housing
DROP COLUMN OwnerAddress,
DROP COLUMN TaxDistrict,
DROP COLUMN PropertyAddress;