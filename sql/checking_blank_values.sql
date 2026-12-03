SELECT
    SUM(
        CASE WHEN Sales IS NULL THEN 1 ELSE 0 END
    ) AS Missing_Sales,

    SUM(
        CASE WHEN Profit IS NULL THEN 1 ELSE 0 END
    ) AS Missing_Profit

FROM Orders;