-- 2.1

INSERT INTO academic.Departments (
    Code,
    Name,
    Description,
    IsActive,
    CreatedAtUtc,
    IsDeleted
)
VALUES (
    'DSAI',
    N'Data Science & Artificial Intelligence',
    N'Data Science department.',
    1,
    SYSUTCDATETIME(),
    0
);


-- 2.2

DECLARE @DsaiDeptId INT;

SELECT @DsaiDeptId = Id
FROM academic.Departments
WHERE Code = 'DSAI';

INSERT INTO academic.Courses (
    DepartmentId,
    Code,
    Title,
    Description,
    CreditHours,
    PassingScore,
    IsActive,
    CreatedAtUtc
)
VALUES (
    @DsaiDeptId,
    'DSAI-101',
    N'Introduction to Data Analysis',
    N'Introduction to data analysis.',
    3.0,
    60.0,
    1,
    SYSUTCDATETIME()
);

-- 2.3

INSERT INTO delivery.AcademicTerms (
    AcademicYear,
    TermCode,
    Name,
    StartDate,
    EndDate,
    RegistrationStartDate,
    RegistrationEndDate,
    Status
)
VALUES (
    2027,
    'SUMMER',
    N'Summer 2027',
    '2027-06-15',
    '2027-08-31',
    '2027-05-01',
    '2027-06-10',
    1
);

-- 2.4

INSERT INTO communication.Announcements (
    SectionId,
    Title,
    Body,
    PublishedAtUtc,
    ExpiresAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    UpdatedAtUtc,
    Status
)
VALUES (
    NULL,
    N'Summer 2027 Registration Opens May 1',
    N'Registration for Summer 2027 opens on 1 May 2027.',
    SYSUTCDATETIME(),
    '2027-06-10T23:59:59',
    1,
    SYSUTCDATETIME(),
    SYSUTCDATETIME(),
    1
);

-- 2.5

INSERT INTO [identity].Roles (
    Code,
    Name,
    Description,
    IsSystem,
    IsDeleted
)
VALUES (
    'TEACHING_ASSISTANT',
    N'Teaching Assistant',
    N'Assists instructors with teaching and grading.',
    0,
    0
);
