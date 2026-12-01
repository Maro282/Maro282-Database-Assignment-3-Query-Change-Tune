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



-- Task 2 — A New Department

-- 2.1
INSERT INTO academic.Departments (Code , Name , IsActive )
VALUES ('DSAI', 'Data Science & Artificial Intelligence' , 0) ; 

-- 2.2
INSERT INTO academic.Courses (DepartmentId , Code , Title , CreditHours , PassingScore , IsActive ) 
VALUES (1056 ,'DSAI-101','Introduction to Data Analysis' , 3 , 60 , 0);

-- 2.3
INSERT INTO delivery.AcademicTerms(AcademicYear , TermCode , Name , StartDate , EndDate , RegistrationStartDate , RegistrationEndDate ) 
VALUES (2027 , 'SUMMER' , 'Summer 2027' , '2027-06-15' , '2027-08-31' , '2027-05-01' , '2027-06-10');

-- 2.4
INSERT INTO communication.Announcements(Title , Body , CreatedByUserId  ) 
VALUES ('Summer 2027 Registration' ,
'Summer 2027 registration opens on 1 May.' ,
1
);

--2.5
INSERT INTO [identity].Roles (Code , Name , Description ) 
VALUES ('TEACHING_AsSSISTANTS' , 'Teaching Assistants' , 'Supports professors, grades assignments, helps' );



-- Task 3 — Invoice Numbers

-- 3.1
CREATE SEQUENCE finance.InvoiceNumberSeq
    AS BIGINT
    START WITH 1
    INCREMENT BY 1;

-- 3.2 
INSERT INTO finance.Invoices (InvoiceNumber , StudentId , TermId ,IssuedAtUtc, DueAtUtc , TotalAmount )
VALUES (
CONCAT('LAB-INV-',YEAR(SYSUTCDATETIME()), '-', FORMAT(NEXT VALUE FOR finance.InvoiceNumberSeq, '000000') ), 
		1 ,
		12 ,
		SYSUTCDATETIME()
		,
		DATEADD(DAY , 30 , SYSUTCDATETIME()),
		4500
		)

-- 3.3
BEGIN TRANSACTION

SELECT NEXT VALUE FOR finance.InvoiceNumberSeq As NumberTakenInsideTran

ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS NumberAfterRollback;


-- Task 4 — Next Summer's Timetable

DECLARE @SourceTermId INT = 12;
DECLARE @Summer2027TermId INT = 13;

INSERT INTO delivery.Sections (CourseId, TermId, SectionCode, Capacity, Location, DeliveryMode, Status)
SELECT CourseId, @Summer2027TermId, SectionCode, Capacity, Location, DeliveryMode, Status
FROM delivery.Sections
WHERE TermId = @SourceTermId;

SELECT * FROM delivery.Sections WHERE TermId = @Summer2027TermId;










