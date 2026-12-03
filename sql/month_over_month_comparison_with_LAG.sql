WITH MonthlySales AS (
    SELECT
        strftime('%Y-%m', "Order Date") AS Sales_Month,
        SUM(Sales) AS Total_Sales
    FROM Orders
    WHERE "Order Date" IS NOT NULL
    GROUP BY Sales_Month
),
WithPrevMonth AS (
    SELECT
        Sales_Month,
        Total_Sales,
        LAG(Total_Sales) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month_Sales
    FROM MonthlySales
)
SELECT
    Sales_Month,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Previous_Month_Sales, 2) AS Previous_Month_Sales,
    ROUND(Total_Sales - Previous_Month_Sales, 2) AS MoM_Diff,
    CASE
        WHEN Previous_Month_Sales IS NULL OR Previous_Month_Sales = 0 THEN NULL
        ELSE ROUND(
            ((Total_Sales - Previous_Month_Sales) / Previous_Month_Sales) * 100,
            2
        )
    END AS MoM_Pct_Change
FROM WithPrevMonth
ORDER BY Sales_Month;