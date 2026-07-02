CREATE TABLE fahadstoredb
(	`id` INT NOT NULL,
	`date` DATE,
    `product` VARCHAR(50) NOT NULL,
    `category` VARCHAR(50) NOT NULL,
	`region` VARCHAR(50) NOT NULL,
	`sales_Rep` VARCHAR(50) NOT NULL,
	`quantity`	INT NOT NULL,
    `unitPrice` DECIMAL (7,2) NOT NULL,
	`salesAmount` DECIMAL (12,2) NOT NULL,
    PRIMARY KEY(`id`));

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/billy/OneDrive/Desktop/New Dataset/Fahad Store Analysis -with PowerBI/Fahad Store Dataset.csv'
INTO TABLE  fahadstoredb
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 📈 SALES PERFORMANCE QUESTIONS
-- 1.  What is the total sales revenue?
SELECT 
	SUM(salesAmount) AS totalSalesRevenue
FROM fahadstoredb;

-- 2. What is the total quantity sold?
SELECT 
	SUM(quantity) AS totalQuantitySold
FROM fahadstoredb;

-- 3. What is the average sales amount per transaction?
SELECT
	AVG(salesAmount) AS AvgSalesAmount
FROM fahadstoredb;

-- 4. What is the highest single sale recorded?
SELECT
	MAX(salesAmount) AS maxSalesAmount
FROM fahadstoredb;

-- 5. What is the lowest sale recorded?
SELECT
	MIN(salesAmount) AS minSalesAmount
FROM fahadstoredb;

-- 6. What is the total sales per month?
SELECT
	MONTH(date) AS months,
    MONTHNAME(date) AS monthName,
    SUM(salesAmount) AS totalSalesAmount
FROM fahadstoredb
GROUP BY 
	MONTH(date),
    MONTHNAME(date)
ORDER BY MONTH(date);

-- 7 Which month has the highest sales?
SELECT
	MONTH(date) AS months,
    MONTHNAME(date) AS monthName,
    SUM(salesAmount) AS totalSalesAmount
FROM fahadstoredb
GROUP BY 
	MONTH(date),
    MONTHNAME(date)
ORDER BY totalSalesAmount DESC;

-- 8. Which month has the lowest sales?
SELECT
	MONTH(date) AS months,
    MONTHNAME(date) AS monthName,
    SUM(salesAmount) AS totalSalesAmount
FROM fahadstoredb
GROUP BY 
	MONTH(date),
    MONTHNAME(date)
ORDER BY totalSalesAmount;

-- 9. What is the sales growth month-over-month?
SELECT 
	YEAR(date) AS years,
    MONTH(date) AS months,
    MONTHNAME(date) AS monthname,
    SUM(salesAmount) AS total_sales,
    LAG(SUM(salesAmount)) OVER (ORDER BY YEAR(date), MONTH(date)) AS prevMonthSales,
    ROUND((SUM(salesAmount) - LAG(SUM(salesAmount)) OVER (ORDER BY YEAR(date), MONTH(date)))
        / LAG(SUM(salesAmount)) OVER (ORDER BY YEAR(date), MONTH(date)) * 100, 2) AS growthPercentage
FROM fahadstoredb
GROUP BY  
	YEAR(date),
    MONTH(date),
    MONTHNAME(date)
ORDER BY 
    months,
	monthname;


-- PRODUCT ANALYSIS QUESTIONS
-- 10. Which product generates the highest revenue?
SELECT
	product,
	SUM(salesAmount) AS revenue
FROM fahadstoredb
GROUP BY product
ORDER BY revenue DESC
LIMIT 1;

-- 11 Which product has the highest quantity sold?
SELECT
	product,
	SUM(quantity) AS productQUantity
FROM fahadstoredb
GROUP BY product
ORDER BY productQuantity DESC
LIMIT 1;

-- 12. Which product has the lowest sales?
SELECT
	product,
	SUM(quantity) AS productQUantity
FROM fahadstoredb
GROUP BY product
ORDER BY productQuantity
LIMIT 1;

-- 13. What is the average price per product?
SELECT
	product,
	ROUND(AVG(unitPrice),2) AS avgUnitPrice
FROM fahadstoredb
GROUP BY product;

-- 14. What are the top 5 best-selling products?
SELECT
	product,
    SUM(salesAmount) AS salesAmount
FROM fahadstoredb
GROUP BY product
ORDER BY salesAmount DESC
LIMIT 5;

-- 15. What are the bottom 5 products by sales?
SELECT
	product,
    SUM(salesAmount) AS salesAmount
FROM fahadstoredb
GROUP BY product
ORDER BY salesAmount 
LIMIT 5;

-- 16. Which category generates the most revenue?
SELECT
	category,
	SUM(salesAmount) AS salesAmount
FROM fahadstoredb
GROUP BY category
ORDER BY salesAmount DESC;

-- 17. Which category sells the most quantity?
SELECT
	category,
	SUM(quantity) AS totalQuantity
FROM fahadstoredb
GROUP BY category
ORDER BY totalQuantity DESC;

-- 18. Which category has the lowest performance?
SELECT
	category,
	SUM(quantity) AS totalQuantity
FROM fahadstoredb
GROUP BY category
ORDER BY totalQuantity ASC;

-- 19. What is the sales distribution by category?
SELECT 
    category,
    SUM(salesAmount) AS totalSales,
    ROUND(SUM(salesAmount) * 100.0 / SUM(SUM(salesAmount)) OVER(), 2    ) AS percentageDistribution
FROM fahadstoredb
GROUP BY category
ORDER BY totalSales DESC;

-- REGIONAL ANALYSIS QUESTIONS
-- 20. Which region has the highest sales?
SELECT
	region,
    SUM(salesAmount) AS totalSales
FROM fahadstoredb
GROUP BY region
ORDER BY totalSales DESC;

-- 21. Which region has the lowest sales?
SELECT
	region,
    SUM(salesAmount) AS totalSales
FROM fahadstoredb
GROUP BY region
ORDER BY totalSales ASC;

-- PRICING & PROFIT INSIGHTS (Even without cost)
-- 22 What is the average unit price overall?
SELECT
	ROUND(AVG(unitPrice),2) AS avgUnitPrice
FROM fahadstoredb;

-- 23 Which product has the highest unit price?
SELECT
	MAX(unitPrice) AS highestUnitPrice
FROM fahadstoredb;

-- 24 Which product has the lowest unit price?
SELECT
	MIN(unitPrice) AS lowestUnitPrice
FROM fahadstoredb;

-- 25 What is the relationship between quantity and sales amount?
SELECT 
    (COUNT(*) * SUM(quantity * salesAmount) - SUM(quantity) * SUM(salesAmount)) / 
    (SQRT((COUNT(*) * SUM(quantity * quantity) - POW(SUM(quantity), 2)) * 
    (COUNT(*) * SUM(salesAmount * salesAmount) - POW(SUM(salesAmount), 2)))) AS correlationCoefficient
FROM fahadstoredb;

-- 26 Are higher prices affecting quantity sold?
SELECT 
    (COUNT(*) * SUM(quantity * unitPrice) - SUM(quantity) * SUM(unitPrice)) / 
    NULLIF(SQRT((COUNT(*) * SUM(quantity * quantity) - POW(SUM(quantity), 2)) *
		(COUNT(*) * SUM(unitPrice * unitPrice) - POW(SUM(unitPrice), 2))), 0    ) AS priceQuantityCorrelation
FROM fahadstoredb;

-- ADVANCED / INSIGHT QUESTIONS
-- 27 What are the top 3 products in each category?
SELECT 
	category, 
    product,
    totalSales
FROM (
    SELECT 
        category, 
        product, 
        SUM(salesAmount) AS totalSales,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY SUM(salesAmount) DESC) AS ranking
    FROM fahadstoredb
    GROUP BY category, product) AS rankedProducts
WHERE ranking <= 3;

-- 28 What are the top 3 sales reps in each region?
SELECT
	region,
	sales_Rep,
    totalSales
FROM (
	SELECT
		region,
        sales_Rep,
        SUM(salesAmount) AS totalSales,
        DENSE_RANK() OVER (PARTITION BY region ORDER BY SUM(salesAmount) DESC) AS ranking
	FROM fahadstoredb
    GROUP BY region, sales_Rep ) AS rankedSalesRep
WHERE ranking <= 3;
 
-- 29 Which products are consistently top-performing monthly?
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(date, '%Y-%m') AS month,
        product,
        SUM(salesAmount) AS total_sales
    FROM fahadstoredb
    GROUP BY month, product
),
ranked_products AS (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY total_sales DESC) AS rank_in_month
    FROM monthly_sales
),
month_count AS (
    SELECT COUNT(DISTINCT DATE_FORMAT(date, '%Y-%m')) AS total_months
    FROM fahadstoredb
)
SELECT 
    r.product
FROM ranked_products r
CROSS JOIN month_count m
WHERE r.rank_in_month <= 3
GROUP BY r.product, m.total_months
HAVING COUNT(*) = m.total_months;

-- 30 Which category is growing the fastest?
WITH categoryMonthlySales AS (
    SELECT 
        category,
        YEAR(date) AS yr,
        MONTH(date) AS mon,
        SUM(salesAmount) AS currentMonthSales,
        LAG(SUM(salesAmount)) OVER (PARTITION BY category ORDER BY YEAR(date), MONTH(date)) AS prevMonthSales
    FROM fahadstoredb
    GROUP BY category, YEAR(date), MONTH(date)
),
growthCalculations AS (
    SELECT 
        category,
        AVG((currentMonthSales - prevMonthSales) / prevMonthSales * 100) AS avgGrowthRate
    FROM categoryMonthlySales
    WHERE prevMonthSales IS NOT NULL
    GROUP BY category
)
SELECT * 
FROM growthCalculations
ORDER BY avgGrowthRate DESC
LIMIT 1;

-- 31.  Which region shows declining sales trends?
WITH monthlyRegionSales AS (
    SELECT 
        region,
        DATE_FORMAT(date, '%Y-%m') AS month,
        SUM(salesAmount) AS totalSales
    FROM fahadstoredb
    GROUP BY 
		region,
        month
),
regionTrend AS (
    SELECT 
        region,
        month,
        totalSales,
        LAG(totalSales) OVER (PARTITION BY region ORDER BY month) AS prevSales
    FROM monthlyRegionSales
)
SELECT 
    region,
    SUM(CASE WHEN totalSales < prevSales THEN 1 ELSE 0 END) AS declineMonths,
    COUNT(*) AS totalMonths
FROM regionTrend
GROUP BY region
ORDER BY declineMonths DESC;

-- 32 Identify seasonal sales patterns.
SELECT 
    MONTHNAME(date) AS monthName,
    ROUND(AVG(salesAmount),2) AS avgMonthlySales,
    MIN(salesAmount) AS minSales,
    MAX(salesAmount) AS maxSales
FROM fahadstoredb
GROUP BY 
	MONTH(date),
    MONTHNAME(date)
ORDER BY MONTH(date);

-- 33. What are the peak sales days?
SELECT 
    DAYNAME(date) AS dayName,
    SUM(salesAmount) AS totalSales,
    COUNT(*) AS totalTransactions,
    ROUND(SUM(salesAmount)/COUNT(*), 2) AS avgSales
FROM fahadstoredb
GROUP BY dayName
ORDER BY totalSales DESC;

-- 34. Which combinations of category and region perform best?
SELECT *
FROM (
    SELECT 
        category,
        region,
        SUM(salesAmount) AS totalSales,
        RANK() OVER (PARTITION BY category ORDER BY SUM(salesAmount) DESC) AS rankInCategory
    FROM fahadstoredb
    GROUP BY 
		category, 
        region
	) t
WHERE rankInCategory = 1;

-- 35. Which sales reps perform best in specific regions?
SELECT *
FROM (
    SELECT 
        region,
        sales_Rep,
        SUM(salesAmount) AS total_sales,
        RANK() OVER (PARTITION BY region ORDER BY SUM(salesAmount) DESC) AS rank_in_region
    FROM fahadstoredb
    GROUP BY region, sales_Rep
) t
WHERE rank_in_region <= 3
ORDER BY region, rank_in_region;


-- KEY INTERPRETATION (based on data)
-- Rice 5kg dominates → staple product, stable demand
-- Groceries growing fast (26%) → strong expansion opportunity
-- Sales fluctuate monthly → seasonal demand (peaks around March–June, August, November)
-- Weekends dominate (Sunday & Saturday) → consumer buying behavior
-- Wednesday is weakest → opportunity for promotions
-- David is top performer in multiple regions → strong sales asset

-- BUSINESS FOCUSED RECOMMENDATION
-- David shouldn't just be selling; he should be mentoring. Create a "David’s Sales Playbook" or have him run a workshop for the other regions to replicate his success.
-- Since Groceries are growing fast, increase your shelf space or digital inventory for these items. Use the stable traffic from Rice sales to cross-sell new Grocery products
-- For the March–June and November peaks, implement Bulk-Buying Promotions two weeks before the peak starts to capture early spenders and reduce the logistical pressure during the actual peak days.

