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


-- Task 5 — Management Reports

-- 5.1
SELECT
    Code,
   Title,
    CreditHours
FROM academic.Courses
ORDER BY CreditHours DESC, Title ASC;

-- 5.2
SELECT TOP (5) *
FROM [identity].StudentProfiles
ORDER BY NEWID();

-- 5.3
SELECT * 
FROM [identity].[Users] 
WHERE Email LIKE ' %'
OR Email LIKE '% '

-- 5.4
SELECT *
FROM [identity].Users
WHERE Email <> LOWER(Email) COLLATE Latin1_General_CS_AS;


-- 5.5
SELECT *
FROM [identity].Users
WHERE Email IS NULL OR EMAIL NOT LIKE '_%@%._%'

-- 5.6
SELECT DISTINCT
            SUBSTRING( Email, CHARINDEX('@', Email) + 1, LEN(Email)) AS EmailProvider
FROM [identity].Users 
WHERE CHARINDEX('@', Email) > 0
  AND LEN(LTRIM(RTRIM(SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email))))) > 0
ORDER BY EmailProvider ASC;

-- 5.7
SELECT *
FROM [identity].Users 
ORDER BY
    CASE WHEN LastLoginAtUtc IS NULL THEN 1 ELSE 0 END ASC,
    LastLoginAtUtc DESC;


-- 5.8
SELECT *
FROM finance.Payments
WHERE PaidAtUtc >= '2026-10-01'
  AND PaidAtUtc < '2026-11-01';


-- 5.9
SELECT
    Id,
    PaidAtUtc,
    CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS DATETIME2(0)) AS PaidAtCairo
FROM finance.Payments 
WHERE CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS TIME) >= '00:00:00'
  AND CAST(PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS TIME) < '05:00:00'

-- 5.10

SELECT
    SectionId,          
    Topic,
    SessionDate
FROM attendance.AttendanceSessions
WHERE DATENAME(WEEKDAY, SessionDate) = 'Friday';


-- 5.11
SELECT
    Id,
    PhoneNumber 
FROM [identity].Users
WHERE PhoneNumber IS NOT NULL
  AND LEN(REPLACE(REPLACE(TRIM(PhoneNumber), ' ', ''), '-', '')) = 11
  AND LEFT(REPLACE(REPLACE(TRIM(PhoneNumber), ' ', ''), '-', ''), 3) IN ('010', '011', '012', '015');

-- 5.12
SELECT
    Id,
    PhoneNumber AS OriginalPhone,
    CASE
        WHEN PhoneNumber IS NULL THEN NULL
        WHEN LEN(TRIM(PhoneNumber)) <= 5 THEN TRIM(PhoneNumber)
        ELSE LEFT(TRIM(PhoneNumber), 3)
             + REPLICATE('*', LEN(TRIM(PhoneNumber)) - 5)
             + RIGHT(TRIM(PhoneNumber), 2)
    END AS MaskedPhoneNumber
FROM [identity].Users 
WHERE PhoneNumber IS NOT NULL;


-- 5.13
SELECT
    Id,
    InvoiceNumber,
    TRY_CAST(
        RIGHT(
            InvoiceNumber,
            CHARINDEX('-', REVERSE(InvoiceNumber)) - 1
        ) AS INT
    ) AS RealNumber
FROM FINANCE.Invoices 
WHERE InvoiceNumber LIKE '%-%'
ORDER BY RealNumber ASC;


-- 5.14
SELECT
    Id as LessonId,
    CASE
        WHEN EstimatedMinutes IS NULL OR EstimatedMinutes < 0 THEN 'Not set'
        ELSE CONCAT(
            EstimatedMinutes / 60,
            ' h ',
            EstimatedMinutes % 60,
            ' min'
        )
    END AS LessonLength
FROM content.Lessons;


-- 5.15
SELECT
    Id as AnnouncementId, 
    Title,
    Body
FROM communication.Announcements
WHERE Title LIKE '%[0-9]%\%%' ESCAPE '\'
   OR Body  LIKE '%[0-9]%\%%' ESCAPE '\';



-- 5.16

SELECT TOP (5) WITH TIES
    Id AS InvoiceId,
    InvoiceNumber,
    TotalAmount,
    IssuedAtUtc
FROM finance.Invoices
WHERE TotalAmount IS NOT NULL
ORDER BY TotalAmount DESC;

-- 5.17
SELECT TOP (10) PERCENT
    Id AS PaymentId,     
    Amount,
    PaidAtUtc
FROM finance.Payments
WHERE Amount IS NOT NULL
ORDER BY Amount DESC, PaymentId ASC;



-- 5.18
SELECT *
FROM delivery.Sections
WHERE Location <> 'Hall A'
   OR Location IS NULL;



-- 5.19
SELECT
    Id AS InvoiceId,
    TotalAmount,
    PaidAmount,
    (TotalAmount - PaidAmount) AS AmountOwed,
    CASE
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS PaymentStatus,
    CASE
        WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS OverdueStatus,
    CAST(
        CASE
            WHEN TotalAmount = 0 THEN 0.0
            ELSE (PaidAmount * 100.0) / TotalAmount
        END AS DECIMAL(5, 1)
    ) AS PercentagePaid
FROM finance.Invoices
WHERE TotalAmount IS NOT NULL
  AND PaidAmount IS NOT NULL
  AND (TotalAmount - PaidAmount) > 0
ORDER BY AmountOwed DESC, InvoiceId ASC;


-- 5.20

SELECT
  *
FROM [identity].Users
ORDER BY CreatedAtUtc DESC, UserId DESC
OFFSET 40 ROWS FETCH NEXT 20 ROWS ONLY;



-- 5.21
 -- We will use Keyset with index 
DECLARE @LastSeenId BIGINT = 500000;

SELECT TOP (50)
    Id,
    ActorUserId,
    ActionCode,
    OccurredAtUtc
FROM operations.AuditLogs
WHERE Id > @LastSeenId
ORDER BY Id ASC;




-- 5.22
SELECT TOP (10)
   Id AS PaymentId,
    InvoiceId,
    Amount,
    PaidAtUtc
FROM finance.Payments
WHERE PaidAtUtc IS NOT NULL
ORDER BY PaidAtUtc DESC, PaymentId DESC;


-- 5.23
SELECT TOP (10)
    UPPER(TRIM(Title)) AS LessonTitle,
    LEN(UPPER(TRIM(Title))) AS TitleLength,
    CASE
        WHEN MAX(EstimatedMinutes) IS NULL THEN 'Not set'
        WHEN MAX(EstimatedMinutes) <= 15 THEN 'Quick'
        WHEN MAX(EstimatedMinutes) <= 45 THEN 'Standard'
        ELSE 'Long'
    END AS LengthCategory
FROM content.Lessons
WHERE IsPublished = 1
  AND Title IS NOT NULL
  AND LEN(TRIM(Title)) > 40
GROUP BY UPPER(TRIM(Title))
ORDER BY TitleLength DESC, LessonTitle ASC;


-- 5.24

SELECT TOP (12)
    FORMAT(DueAtUtc, 'yyyy-MM') AS DueMonth,
    CurrencyCode,
    CASE 
    WHEN PaidAmount > 0 THEN 'Partially Paid' 
    ELSE 'Not Paid'
    END AS PaymentState,
    COUNT(*) AS InvoiceCount,
    SUM(TotalAmount - PaidAmount) AS TotalAmountOwed
FROM finance.Invoices
WHERE DueAtUtc < CAST(SYSUTCDATETIME() AS DATE)
  AND PaidAmount < TotalAmount
GROUP BY
    FORMAT(DueAtUtc, 'yyyy-MM'),
    CurrencyCode,
    CASE WHEN PaidAmount > 0 THEN 'Partially Paid' ELSE 'Not Paid' END
ORDER BY DueMonth DESC, CurrencyCode ASC, PaymentState ASC;




-- Task 6 — Reading the Plan


SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT TOP (15)
i.InvoiceNumber,
sp.StudentNumber,
i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



-- Task 7 — Make It Faster

CREATE INDEX IX_Users_Email ON [identity].Users (Email) INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName ON [identity].Users (LastName) INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber);



-- 7.1 

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-01'
AND CreatedAtUtc < '2026-04-01';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


-- 7.2 

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc,
SYSUTCDATETIME()) <= 30;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, @Now)
AND PaidAtUtc <= @Now;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



-- 7.3

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- 7.4

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



-- 7.5
 -- The solution is to make the index covering or includes the selected columns in the query
 CREATE INDEX IX_Invoices_InvoiceNumber_Covering
ON finance.Invoices (InvoiceNumber)
INCLUDE (TotalAmount, PaidAmount);

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= N'LAB-INV-2026-000001';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= N'LAB-INV-2026-000001';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


-- 7.6

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After  If the column uses Case-Insensitive Collation we can use this query instead
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DECLARE @Email NVARCHAR(320) = N'...';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



-- 7.7

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DECLARE @LastName NVARCHAR(100) = N'Hassan';
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL
OR LastName = @LastName);


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DECLARE @LastName NVARCHAR(100) = N'Hassan';

IF @LastName IS NULL
BEGIN
    SELECT Id, FirstName, Email
    FROM [identity].Users;
END
ELSE
BEGIN
    SELECT Id, FirstName, Email
    FROM [identity].Users
    WHERE LastName = @LastName;
END


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



-- 7.8

 -- Before 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

SELECT Id, StudentId, FinalScore
FROM delivery.Enrollments
WHERE FinalScore * 2 = 180;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- After 
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


SELECT Id, StudentId, FinalScore
FROM delivery.Enrollments
WHERE FinalScore = 90;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;




-- 8 

-- I HAVE USED QUERY FROM TASK 6 AS OBTAINED AN WORNING OF SPILL DATA AT THE SORTING OPERATION
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT TOP (15)
i.InvoiceNumber,
sp.StudentNumber,
i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- THE SUGGESTED SOLUTION

BEGIN TRANSACTION;

-- Step 1: Add computed column
ALTER TABLE finance.Invoices
ADD Remaining AS (TotalAmount - PaidAmount) PERSISTED;


-- Step 2: Create index
CREATE INDEX IX_Invoices_Remaining
ON finance.Invoices (Remaining DESC)
INCLUDE (InvoiceNumber, StudentId, DueAtUtc);


-- Step 3: Execute optimized query
SELECT TOP (15)
    i.InvoiceNumber,
    sp.StudentNumber,
    i.Remaining,
    CASE
        WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME())
            THEN 'Urgent'
        ELSE 'Normal'
    END AS Urgency
FROM finance.Invoices i
INNER JOIN [identity].StudentProfiles sp
    ON sp.Id = i.StudentId
WHERE i.Remaining > 0
  AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY i.Remaining DESC;


-- Step 4: Rollback all changes
ROLLBACK TRANSACTION;



-- Task 11 — End of Semester Changes

-- 11.1
UPDATE academic.Courses 
SET PassingScore = 65 
WHERE Code LIKE '%DSAI%'; 

-- 11.2
Select * from delivery.Enrollments  WHERE EnrollmentStatusId = 4 
  AND FinalScore IS NOT NULL;

UPDATE delivery.Enrollments
SET FinalGrade = CASE
    WHEN FinalScore >= 90 THEN 'A'
    WHEN FinalScore >= 80 THEN 'B'
    WHEN FinalScore >= 70 THEN 'C'
    WHEN FinalScore >= 60 THEN 'D'
    ELSE 'F'
END
WHERE EnrollmentStatusId = 4 
  AND FinalScore IS NOT NULL;


 -- 11.3
DELETE FROM [identity].Roles 
WHERE Id = 6;

-- 11.4
-- 1. Build the staging table 
CREATE TABLE finance.PaymentStaging (
    Id                BIGINT         NOT NULL,
    InvoiceId         BIGINT         NOT NULL,
    PaymentMethodId   TINYINT        NOT NULL,
    Amount            DECIMAL(12, 2) NOT NULL,
    CurrencyCode      CHAR(3)        NOT NULL,
    ExternalReference NVARCHAR(200)  NULL,
    PaidAtUtc         DATETIME2(0)   NULL,
    CreatedByUserId   BIGINT         NOT NULL,
    CreatedAtUtc      DATETIME2(0)   NOT NULL,
    Kind              TINYINT        NOT NULL,
    Status            TINYINT        NOT NULL
);

INSERT INTO finance.PaymentStaging (
    Id,
    InvoiceId,
    PaymentMethodId,
    Amount,
    CurrencyCode,
    ExternalReference,
    PaidAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    Kind,
    Status
)
VALUES
    (1, 101, 1, 500.00,  'EGP', N'EXT-001', CAST(SYSUTCDATETIME() AS DATETIME2(0)), 1, CAST(SYSUTCDATETIME() AS DATETIME2(0)), 1, 1),
    (2, 102, 2, 1200.50, 'EGP', N'EXT-002', CAST(SYSUTCDATETIME() AS DATETIME2(0)), 1, CAST(SYSUTCDATETIME() AS DATETIME2(0)), 1, 1),
    (3, 103, 1, 250.00,  'USD', NULL,      CAST(SYSUTCDATETIME() AS DATETIME2(0)), 1, CAST(SYSUTCDATETIME() AS DATETIME2(0)), 1, 1);

    -- Only for checking 
SELECT * FROM finance.PaymentStaging;

-- Truncate 

TRUNCATE TABLE finance.PaymentStaging;



-- Task 12 — The Auditors Are Coming

-- 12.1
SELECT
    Id AS AuditLogId,
    EntitySchema,
    EntityName,
    EntityKey,
    OccurredAtUtc,
    CAST(OccurredAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS DATETIME2(0)) AS OccurredAtCairo,
    ActorUserId,
    ActionCode
FROM operations.AuditLogs
WHERE EntityName = 'Invoices'
ORDER BY OccurredAtUtc DESC, Id DESC;

-- 12.2
-- Firstly create the table to archive data in it
CREATE TABLE dbo.AnnouncementsArchive (
        AnnouncementId BIGINT  NOT NULL,
        Title          NVARCHAR(200) NOT NULL,
        Body           NVARCHAR(MAX) NULL,
        ExpiresAtUtc   DATETIME2(0)  NOT NULL,
        CreatedAtUtc   DATETIME2(0)  NOT NULL,
        ArchivedAtUtc  DATETIME2(0)  NOT NULL
    );


DECLARE @CutoffUtc   DATETIME2(0) = CAST(DATEADD(MONTH, -6, SYSUTCDATETIME()) AS DATETIME2(0));
DECLARE @ArchivedAt  DATETIME2(0) = CAST(SYSUTCDATETIME() AS DATETIME2(0));

DELETE FROM communication.Announcements
OUTPUT
    deleted.Id,
    deleted.Title,
    deleted.Body,
    deleted.ExpiresAtUtc,
    deleted.CreatedAtUtc,
    @ArchivedAt AS ArchivedAtUtc
INTO dbo.AnnouncementsArchive (
    AnnouncementId,
    Title,
    Body,
    ExpiresAtUtc,
    CreatedAtUtc,
    ArchivedAtUtc
)
WHERE ExpiresAtUtc < @CutoffUtc;