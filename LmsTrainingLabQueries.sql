Use LmsTrainingLab

-- Task 1 — The Finance Meeting

-- 1.1
SELECT 
	I.InvoiceNumber , 
	I.StudentId , 
	I.TotalAmount ,
	I.PaidAmount ,
	I.TotalAmount - I.PaidAmount as AmountLeft ,
    DATEDIFF(DAY, I.DueAtUtc ,SYSDATETIME()) as DaysLate
INTO #LateInvoices
FROM 
finance.Invoices I 
WHERE I.PaidAmount < I.TotalAmount AND I.DueAtUtc < SYSDATETIME();

-- 1.2
SELECT *,
	CASE 
		WHEN DaysLate > 60 OR AmountLeft > 10000 THEN 'Urgent'
		WHEN DaysLate > 30 THEN 'Medium'
		ELSE 'Low'
	END AS Priority
FROM #LateInvoices ;

-- 1.3
-- We will use CTE (Common Table Expression)

WITH PrioritizedInvoices AS (
	SELECT *,
		CASE 
			WHEN DaysLate > 60 OR AmountLeft > 10000 THEN 'Urgent'
			WHEN DaysLate > 30 THEN 'Medium'
			ELSE 'Low'
		END AS Priority
	FROM #LateInvoices 
)
SELECT *
FROM PrioritizedInvoices 
ORDER BY 
       CASE Priority
			WHEN 'Urgent' THEN 1
			WHEN 'Medium' THEN 2
			ELSE 3
		END ASC , AmountLeft DESC;






