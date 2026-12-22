/*
PROJECT: UAE Logistics Delivery Analytics
DATABASE: SQLite
TABLE: deliveries

SQL PORTFOLIO
Days 12–14: Basic, Intermediate and Advanced SQL
*/

/* SECTION 1: BASIC SQL */

/* 1. View the first 10 records */
SELECT *
FROM deliveries
LIMIT 10;

/* 2. Count total deliveries */
SELECT COUNT(*) AS total_deliveries
FROM deliveries;

/* 3. View all delivery statuses */
SELECT DISTINCT Delivery_Status
FROM deliveries
ORDER BY Delivery_Status;

/* SECTION 2: FILTERING AND SORTING */

/* 4. Find all delayed deliveries */
SELECT *
FROM deliveries
WHERE Delivery_Status = 'Delayed';

/* 5. Find deliveries from Dubai */
SELECT *
FROM deliveries
WHERE Emirate = 'Dubai';

/* 6. Sort deliveries by delivery cost (highest first) */
SELECT *
FROM deliveries
ORDER BY Delivery_Cost_AED DESC
LIMIT 10;

/* 7. Find deliveries with customer ratings above 4 */
SELECT *
FROM deliveries
WHERE Customer_Rating > 4;

/* SECTION 3: AGGREGATION AND BUSINESS ANALYSIS */

/* 8. Count deliveries by status */
SELECT
    Delivery_Status,
    COUNT(*) AS total_deliveries
FROM deliveries
GROUP BY Delivery_Status
ORDER BY total_deliveries DESC;

/* 9. Count deliveries by emirate */
SELECT
    Emirate,
    COUNT(*) AS total_deliveries
FROM deliveries
GROUP BY Emirate
ORDER BY total_deliveries DESC;

/* 10. Calculate average delivery cost by emirate */
SELECT
    Emirate,
    ROUND(AVG(Delivery_Cost_AED), 2) AS average_cost
FROM deliveries
GROUP BY Emirate
ORDER BY average_cost DESC;

/* 11. Calculate average customer rating by delivery partner */
SELECT
    Delivery_Partner,
    ROUND(AVG(Customer_Rating), 2) AS average_rating
FROM deliveries
GROUP BY Delivery_Partner
ORDER BY average_rating DESC;

/* 12. Count failed deliveries by delivery partner */
SELECT
    Delivery_Partner,
    COUNT(*) AS failed_deliveries
FROM deliveries
WHERE Delivery_Status = 'Failed'
GROUP BY Delivery_Partner
ORDER BY failed_deliveries DESC;

/* SECTION 4: ADVANCED SQL */

/* 13. Categorise delivery costs */
SELECT
    Delivery_ID,
    Delivery_Cost_AED,
    CASE
        WHEN Delivery_Cost_AED >= 40 THEN 'High Cost'
        WHEN Delivery_Cost_AED >= 20 THEN 'Medium Cost'
        ELSE 'Low Cost'
    END AS Cost_Category
FROM deliveries
LIMIT 20;

/* 14. Count each delivery status by emirate */
SELECT
    Emirate,
    SUM(CASE WHEN Delivery_Status = 'Delivered' THEN 1 ELSE 0 END) AS delivered,
    SUM(CASE WHEN Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS delayed,
    SUM(CASE WHEN Delivery_Status = 'Failed' THEN 1 ELSE 0 END) AS failed,
    SUM(CASE WHEN Delivery_Status = 'Returned' THEN 1 ELSE 0 END) AS returned
FROM deliveries
GROUP BY Emirate
ORDER BY Emirate;

/* 15. Calculate failure rate by delivery partner */
SELECT
    Delivery_Partner,
    COUNT(*) AS total_deliveries,
    SUM(CASE WHEN Delivery_Status = 'Failed' THEN 1 ELSE 0 END) AS failed_deliveries,
    ROUND(
        100.0 * SUM(CASE WHEN Delivery_Status = 'Failed' THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS failure_rate
FROM deliveries
GROUP BY Delivery_Partner
ORDER BY failure_rate DESC;

/* SECTION 5: SUBQUERIES */

/* 16. Find deliveries costing more than the overall average */
SELECT
    Delivery_ID,
    Emirate,
    Delivery_Cost_AED
FROM deliveries
WHERE Delivery_Cost_AED > (
    SELECT AVG(Delivery_Cost_AED)
    FROM deliveries
)
ORDER BY Delivery_Cost_AED DESC
LIMIT 20;

/* 17. Find emirates with more delayed deliveries than the average
   delayed delivery count per emirate */
SELECT
    Emirate,
    COUNT(*) AS delayed_deliveries
FROM deliveries
WHERE Delivery_Status = 'Delayed'
GROUP BY Emirate
HAVING COUNT(*) > (
    SELECT AVG(delayed_count)
    FROM (
        SELECT COUNT(*) AS delayed_count
        FROM deliveries
        WHERE Delivery_Status = 'Delayed'
        GROUP BY Emirate
    )
)
ORDER BY delayed_deliveries DESC;

/* SECTION 6: COMMON TABLE EXPRESSIONS (CTEs) */

/* 18. Find delay rate by emirate */
WITH EmirateStats AS (
    SELECT
        Emirate,
        COUNT(*) AS total_deliveries,
        SUM(CASE WHEN Delivery_Status = 'Delayed' THEN 1 ELSE 0 END)
            AS delayed_deliveries
    FROM deliveries
    GROUP BY Emirate
)
SELECT
    Emirate,
    total_deliveries,
    delayed_deliveries,
    ROUND(
        100.0 * delayed_deliveries / total_deliveries, 2
    ) AS delay_rate
FROM EmirateStats
ORDER BY delay_rate DESC;

/* 19. Identify delivery partners with the highest failure rates */
WITH PartnerStats AS (
    SELECT
        Delivery_Partner,
        COUNT(*) AS total_deliveries,
        SUM(CASE WHEN Delivery_Status = 'Failed' THEN 1 ELSE 0 END)
            AS failed_deliveries
    FROM deliveries
    GROUP BY Delivery_Partner
)
SELECT
    Delivery_Partner,
    total_deliveries,
    failed_deliveries,
    ROUND(
        100.0 * failed_deliveries / total_deliveries, 2
    ) AS failure_rate
FROM PartnerStats
ORDER BY failure_rate DESC;