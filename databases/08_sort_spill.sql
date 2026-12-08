
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;

-- Step 1: Build the Large Test Table

DROP TABLE IF EXISTS dbo.LargeTable;

CREATE TABLE dbo.LargeTable (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Category VARCHAR(50) NOT NULL,
    UnindexedValue VARCHAR(100) NOT NULL,
    Payload VARCHAR(500) NOT NULL
);

-- Step 2: Insert 100,000 Rows

INSERT INTO dbo.LargeTable (Category, UnindexedValue, Payload)
SELECT TOP (100000)
    ActionCode,
    EntityName,
    REPLICATE('X', 200)
FROM operations.AuditLogs;

-- Step 3: Cause Cardinality Underestimation

UPDATE STATISTICS dbo.LargeTable
WITH ROWCOUNT = 1, PAGECOUNT = 1;

-- Step 4: Execute Query Before Fix

DROP TABLE IF EXISTS #SortSink;

SELECT TOP (100000)
    UnindexedValue,
    Payload
INTO #SortSink
FROM dbo.LargeTable
ORDER BY UnindexedValue, Payload;

-- Step 5: Fix Statistics

UPDATE STATISTICS dbo.LargeTable WITH FULLSCAN;

-- Step 6: Execute Query After Fix

DROP TABLE IF EXISTS #SortSink;

SELECT TOP (100000)
    UnindexedValue,
    Payload
INTO #SortSink
FROM dbo.LargeTable
ORDER BY UnindexedValue, Payload
OPTION (RECOMPILE, MIN_GRANT_PERCENT = 15);
