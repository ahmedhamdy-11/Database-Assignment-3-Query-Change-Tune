
-- 11.1

UPDATE academic.Courses
SET PassingScore = 65
WHERE Code LIKE 'DSAI-%';

-- 11.2

UPDATE delivery.Enrollments
SET FinalGrade =
    CASE
        WHEN FinalScore >= 90 THEN 'A'
        WHEN FinalScore >= 80 THEN 'B'
        WHEN FinalScore >= 70 THEN 'C'
        WHEN FinalScore >= 60 THEN 'D'
        ELSE 'F'
    END
WHERE FinalScore IS NOT NULL;

-- 11.3

DELETE FROM [identity].Roles
WHERE Code = 'TEACHING_ASSISTANT';

-- 11.4

DROP TABLE IF EXISTS finance.PaymentStaging;

CREATE TABLE finance.PaymentStaging (
    StagingId INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceId BIGINT NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    CurrencyCode CHAR(3) NOT NULL,
    PaymentMethodCode VARCHAR(30) NOT NULL,
    ExternalReference NVARCHAR(100),
    PaidAtUtc DATETIME2 NOT NULL
);

INSERT INTO finance.PaymentStaging
    (InvoiceId, Amount, CurrencyCode, PaymentMethodCode, ExternalReference, PaidAtUtc)
VALUES
    (1, 1500.00, 'EGP', 'FAWRY', 'REF-STG-001', SYSUTCDATETIME()),
    (2, 2200.00, 'EGP', 'VODAFONE_CASH', 'REF-STG-002', SYSUTCDATETIME()),
    (3, 3100.00, 'EGP', 'CREDIT_CARD', 'REF-STG-003', SYSUTCDATETIME());

TRUNCATE TABLE finance.PaymentStaging;

-- 11.5

DROP TABLE IF EXISTS finance.PaymentStaging;
DROP TABLE IF EXISTS dbo.EnterpriseEntityExample;
DROP TABLE IF EXISTS #LateInvoices;
