CREATE DATABASE online_retail;


USE online_retail;
-- 1. Calculate total sales for sale transactions
SELECT
    SUM(SalesCustom) AS total_sales
FROM data_clean
WHERE TransactionType = 'Sale';

-- 2. Calculate sales by month
SELECT
    YEAR(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')) AS sales_year,
    MONTH(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')) AS sales_month,
    SUM(SalesCustom) AS total_sales
FROM data_clean
WHERE TransactionType = 'Sale'
GROUP BY
    YEAR(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')),
    MONTH(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i'))
ORDER BY sales_year, sales_month;



SELECT
    TransactionType,
    SUM(SalesCustom) AS total_sales
FROM data_clean
WHERE MONTH(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')) = 11
  AND YEAR(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')) = 2011
GROUP BY TransactionType;


-- 4. Top 10 products by total sales
SELECT
    StockCode,
    Description,
    SUM(SalesCustom) AS total_sales
FROM data_clean
WHERE TransactionType = 'Sale'
GROUP BY StockCode, Description
ORDER BY total_sales DESC
LIMIT 10;




-- 5. Top 10 customers by total sales
SELECT
    CustomerID,
    SUM(SalesCustom) AS total_sales,
    COUNT(DISTINCT `ï»؟InvoiceNo`) AS invoice_count
FROM data_clean
WHERE TransactionType = 'Sale'
  AND CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY total_sales DESC
LIMIT 10;



-- 6. Test whether frequent customers generate higher sales
SELECT
    CASE
        WHEN invoice_count BETWEEN 1 AND 2 THEN 'Low Frequency'
        WHEN invoice_count BETWEEN 3 AND 5 THEN 'Medium Frequency'
        ELSE 'High Frequency'
    END AS frequency_group,
    COUNT(*) AS customer_count,
    ROUND(AVG(total_sales), 2) AS average_sales
FROM (
    SELECT
        CustomerID,
        COUNT(DISTINCT `ï»؟InvoiceNo`) AS invoice_count,
        SUM(SalesCustom) AS total_sales
    FROM data_clean
    WHERE TransactionType = 'Sale'
      AND CustomerID IS NOT NULL
      AND CustomerID <> 0
    GROUP BY CustomerID
) AS customer_summary
GROUP BY frequency_group
ORDER BY average_sales DESC;







-- 7. Compare sales between two periods using CASE WHEN
SELECT
    CASE
        WHEN STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')
             < '2011-11-01'
        THEN 'Sep-Oct 2011'
        ELSE 'Nov-Dec 2011'
    END AS period,
    ROUND(SUM(SalesCustom), 2) AS total_sales
FROM data_clean
WHERE TransactionType = 'Sale'
  AND STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')
      >= '2011-09-01'
  AND STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')
      < '2012-01-01'
GROUP BY period
ORDER BY period;





-- 8. Identify potentially inactive customers
SELECT
    CustomerID,
    MAX(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i')) AS last_purchase,
    ROUND(SUM(SalesCustom), 2) AS total_sales
FROM data_clean
WHERE TransactionType = 'Sale'
  AND CustomerID IS NOT NULL
  AND CustomerID <> 0
GROUP BY CustomerID
HAVING MAX(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i'))
       < DATE_SUB(
           (SELECT MAX(STR_TO_DATE(InvoiceDate, '%d/%m/%y %H:%i'))
            FROM data_clean),
           INTERVAL 90 DAY
       )
ORDER BY total_sales DESC
LIMIT 10;


