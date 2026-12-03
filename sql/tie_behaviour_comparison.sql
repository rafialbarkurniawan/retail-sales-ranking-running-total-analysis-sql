WITH Sample AS (
    SELECT 'A' AS Name, 100 AS Sales
    UNION ALL
    SELECT 'B', 100
    UNION ALL
    SELECT 'C', 80
)
SELECT
    Name,
    Sales,
    ROW_NUMBER() OVER (ORDER BY Sales DESC, Name) AS RowNum,
    RANK() OVER (ORDER BY Sales DESC) AS RankNum,
    DENSE_RANK() OVER (ORDER BY Sales DESC) AS DenseRankNum
FROM Sample
ORDER BY RowNum;