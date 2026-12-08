    
SET STATISTICS IO ON;
SET STATISTICS TIME ON;


-- 7.1

SELECT
    Id,
    Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-01'
  AND CreatedAtUtc < '2026-04-01';


-- 7.2

SELECT
    Id,
    InvoiceId,
    Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, SYSUTCDATETIME());


-- 7.3

SELECT
    Id,
    FirstName,
    LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';


-- 7.4

SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;


-- 7.5

SELECT
    Id,
    TotalAmount,
    PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';


-- 7.6

DECLARE @Email NVARCHAR(320) = N'academic.office@northbridge.edu';

SELECT
    Id,
    FirstName,
    LastName
FROM [identity].Users
WHERE Email = @Email;


-- 7.7

DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT
    Id,
    FirstName,
    Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName)
OPTION (RECOMPILE);

-- 7.8 Slow Query

SELECT
    Id,
    FirstName,
    LastName
FROM [identity].Users
WHERE ISNULL(LastName, '') = N'Hassan';


-- 7.8 Fast Query
SELECT
    Id,
    FirstName,
    LastName
FROM [identity].Users
WHERE LastName = N'Hassan';


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
