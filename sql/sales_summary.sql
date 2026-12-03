SELECT
    Region,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    COUNT(DISTINCT "Order ID") AS Total_Orders
FROM Orders
GROUP BY Region
ORDER BY Total_Sales DESC;