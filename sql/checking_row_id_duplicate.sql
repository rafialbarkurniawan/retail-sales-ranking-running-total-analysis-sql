SELECT
    "Row ID",
    COUNT(*) AS Duplicate_Count
FROM Orders
GROUP BY "Row ID"
HAVING COUNT(*) > 1;