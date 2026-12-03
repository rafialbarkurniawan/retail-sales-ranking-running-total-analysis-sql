WITH CustomerSales AS (
    SELECT
        "Customer ID",
        "Customer Name",
        ROUND(SUM(Sales), 2) AS Total_Sales
    FROM Orders
    GROUP BY
        "Customer ID",
        "Customer Name"
)
SELECT
    "Customer ID",
    "Customer Name",
    Total_Sales,
    ROW_NUMBER() OVER (
        ORDER BY Total_Sales DESC, "Customer ID"
    ) AS Row_Number,
    RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank,
    DENSE_RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Dense_Rank
FROM CustomerSales
ORDER BY Total_Sales DESC, "Customer ID";