-- 1.1 & 1.2

DROP TABLE IF EXISTS #LateInvoices;

SELECT
    InvoiceNumber,
    StudentId,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS Remaining,
    DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME()) AS DaysLate,
    CASE
        WHEN DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME())
             OR TotalAmount - PaidAmount > 10000  THEN 'Urgent'
        WHEN DueAtUtc < DATEADD(DAY, -30, SYSUTCDATETIME()) THEN 'Medium'
        ELSE 'Low'
    END AS Priority
INTO #LateInvoices
FROM finance.Invoices
WHERE DueAtUtc < SYSUTCDATETIME()
  AND PaidAmount < TotalAmount;


-- 1.3

SELECT *
FROM #LateInvoices
ORDER BY
    CASE Priority
        WHEN 'Urgent' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 3
    END,
    Remaining DESC;

