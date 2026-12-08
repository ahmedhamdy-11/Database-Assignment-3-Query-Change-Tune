				
-- 4.1

DECLARE @Summer2027TermId INT;

SELECT @Summer2027TermId = Id
FROM delivery.AcademicTerms
WHERE AcademicYear = 2027
  AND TermCode = 'SUMMER';


DECLARE @MostRecentTermId INT;

SELECT TOP 1 @MostRecentTermId = Id
FROM delivery.AcademicTerms
ORDER BY StartDate DESC;


-- 4.2

INSERT INTO delivery.Sections (
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
)
SELECT
    CourseId,
    @Summer2027TermId,
    SectionCode,
    Capacity,
    Location,
    SYSUTCDATETIME(),
    DeliveryMode,
    Status
FROM delivery.Sections
WHERE TermId = @MostRecentTermId;


-- 4.3

SELECT
    Id AS SectionId,
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    DeliveryMode,
    Status
FROM delivery.Sections
WHERE TermId = @Summer2027TermId;
