
-- Step 1: Create Website Catalog

DROP TABLE IF EXISTS dbo.WebsiteCourseCatalog;

CREATE TABLE dbo.WebsiteCourseCatalog (
    CourseId INT PRIMARY KEY,
    Code VARCHAR(30) NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    CreditHours DECIMAL(4,1) NOT NULL,
    IsVisible BIT NOT NULL,
    LastSyncedAtUtc DATETIME2 NOT NULL
);

-- Run 1: Initial Sync

MERGE dbo.WebsiteCourseCatalog AS target
USING (
    SELECT Id, Code, Title, CreditHours, IsActive
    FROM academic.Courses
) AS source
ON target.CourseId = source.Id

WHEN MATCHED AND (
    target.Code <> source.Code
    OR target.Title <> source.Title
    OR target.CreditHours <> source.CreditHours
    OR target.IsVisible <> source.IsActive
)
THEN UPDATE SET
    Code = source.Code,
    Title = source.Title,
    CreditHours = source.CreditHours,
    IsVisible = source.IsActive,
    LastSyncedAtUtc = SYSUTCDATETIME()

WHEN NOT MATCHED BY TARGET AND source.IsActive = 1
THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible, LastSyncedAtUtc)
VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1, SYSUTCDATETIME())

OUTPUT $action AS ActionType, inserted.CourseId;

-- Modify Courses

UPDATE academic.Courses
SET Title = N'Introduction to Computer Science (2027 Edition)'
WHERE Id = 1;

UPDATE academic.Courses
SET IsActive = 0
WHERE Id = 2;

-- Run 2: Update Website Catalog

MERGE dbo.WebsiteCourseCatalog AS target
USING (
    SELECT Id, Code, Title, CreditHours, IsActive
    FROM academic.Courses
) AS source
ON target.CourseId = source.Id

WHEN MATCHED AND (
    target.Code <> source.Code
    OR target.Title <> source.Title
    OR target.CreditHours <> source.CreditHours
    OR target.IsVisible <> source.IsActive
)
THEN UPDATE SET
    Code = source.Code,
    Title = source.Title,
    CreditHours = source.CreditHours,
    IsVisible = source.IsActive,
    LastSyncedAtUtc = SYSUTCDATETIME()

WHEN NOT MATCHED BY TARGET AND source.IsActive = 1
THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible, LastSyncedAtUtc)
VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1, SYSUTCDATETIME())

OUTPUT $action AS ActionType, inserted.CourseId;

-- Run 3: Check That Nothing Changes

MERGE dbo.WebsiteCourseCatalog AS target
USING (
    SELECT Id, Code, Title, CreditHours, IsActive
    FROM academic.Courses
) AS source
ON target.CourseId = source.Id

WHEN MATCHED AND (
    target.Code <> source.Code
    OR target.Title <> source.Title
    OR target.CreditHours <> source.CreditHours
    OR target.IsVisible <> source.IsActive
)
THEN UPDATE SET
    Code = source.Code,
    Title = source.Title,
    CreditHours = source.CreditHours,
    IsVisible = source.IsActive,
    LastSyncedAtUtc = SYSUTCDATETIME()

WHEN NOT MATCHED BY TARGET AND source.IsActive = 1
THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible, LastSyncedAtUtc)
VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1, SYSUTCDATETIME())

OUTPUT $action AS ActionType, inserted.CourseId;

-- Restore Original Data

UPDATE academic.Courses
SET Title = N'Introduction to Computer Science'
WHERE Id = 1;

UPDATE academic.Courses
SET IsActive = 1
WHERE Id = 2;
