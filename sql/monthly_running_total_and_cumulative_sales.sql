WITH MonthlySales AS (
    SELECT
        strftime('%Y-%m', "Order Date") AS Sales_Month,
        SUM(Sales) AS Total_Sales
    FROM Orders
    WHERE "Order Date" IS NOT NULL
    GROUP BY Sales_Month
)
SELECT
    Sales_Month,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(
        SUM(Total_Sales) OVER (
            ORDER BY Sales_Month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS Cumulative_Sales
FROM MonthlySales
ORDER BY Sales_Month;