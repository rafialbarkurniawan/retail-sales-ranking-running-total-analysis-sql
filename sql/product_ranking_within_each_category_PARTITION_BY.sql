WITH ProductSales AS (
    SELECT
        Category,
        "Sub-Category",
        "Product Name",
        SUM(Sales) AS Total_Sales
    FROM Orders
    GROUP BY
        Category,
        "Sub-Category",
        "Product Name"
)
SELECT
    Category,
    "Sub-Category",
    "Product Name",
    ROUND(Total_Sales, 2) AS Total_Sales,
    RANK() OVER (
        PARTITION BY Category
        ORDER BY Total_Sales DESC
    ) AS Category_Rank
FROM ProductSales
ORDER BY
    Category,
    Category_Rank,
    "Product Name";