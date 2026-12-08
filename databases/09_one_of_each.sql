
-- 9.1

SELECT DISTINCT UnindexedValue
FROM dbo.LargeTable;

-- 9.2

CREATE INDEX IX_LargeTable_UnindexedValue
ON dbo.LargeTable (UnindexedValue);

SELECT DISTINCT UnindexedValue
FROM dbo.LargeTable;

-- 9.3

SELECT DISTINCT Id
FROM dbo.LargeTable;
