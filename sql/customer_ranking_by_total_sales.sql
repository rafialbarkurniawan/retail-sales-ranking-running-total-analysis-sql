WITH CustomerSales AS (
    SELECT
        "Customer ID",
        "Customer Name",
        SUM(Sales) AS Total_Sales
    FROM Orders
    GROUP BY
        "Customer ID",
        "Customer Name"
)
SELECT
    "Customer ID",
    "Customer Name",
    ROUND(Total_Sales, 2) AS Total_Sales,
    RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank
FROM CustomerSales
ORDER BY Sales_Rank, "Customer Name";