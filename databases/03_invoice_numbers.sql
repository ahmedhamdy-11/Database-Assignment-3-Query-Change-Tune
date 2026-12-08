
-- 3.1

CREATE SEQUENCE finance.InvoiceNumberSeq
    AS INT
    START WITH 1
    INCREMENT BY 1;

-- 3.2

DECLARE @Number INT = NEXT VALUE FOR finance.InvoiceNumberSeq;

DECLARE @InvoiceNumber VARCHAR(30) =
    'LAB-INV-2026-' + RIGHT('000000' + CAST(@Number AS VARCHAR(6)), 6);

DECLARE @StudentId BIGINT;

SELECT TOP 1 @StudentId = Id
FROM [identity].StudentProfiles
ORDER BY Id;

DECLARE @TermId INT;

SELECT TOP 1 @TermId = Id
FROM delivery.AcademicTerms
ORDER BY StartDate DESC;

INSERT INTO finance.Invoices (
    InvoiceNumber,
    StudentId,
    TermId,
    CurrencyCode,
    IssuedAtUtc,
    DueAtUtc,
    TotalAmount,
    PaidAmount,
    CreatedAtUtc,
    Status
)
VALUES (
    @InvoiceNumber,
    @StudentId,
    @TermId,
    'EGP',
    SYSUTCDATETIME(),
    DATEADD(DAY, 30, SYSUTCDATETIME()),
    4500,
    0,
    SYSUTCDATETIME(),
    1
);

SELECT *
FROM finance.Invoices
WHERE InvoiceNumber = @InvoiceNumber;

-- 3.3

BEGIN TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS NumberInsideTransaction;

ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS NumberAfterRollback;
