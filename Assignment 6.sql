-- Q1
SELECT WardId, COUNT(*) AS PatientCount
FROM Patients
GROUP BY WardId;

-- Q2
SELECT AVG(Salary) AS AverageSalary
FROM Consultants;

-- Q3
SELECT
    MIN(Salary) AS MinSalary,
    MAX(Salary) AS MaxSalary,
    AVG(Salary) AS AvgSalary,
    SUM(Salary) AS TotalSalary
FROM Consultants;

-- Q4
SELECT WardId, COUNT(*) AS PatientCount
FROM Patients
GROUP BY WardId
ORDER BY PatientCount DESC;

-- Q5
SELECT PatientId, SUM(Quantity) AS TotalQuantity
FROM DrugAdministrations
GROUP BY PatientId;

-- Q6
SELECT PatientId, COUNT(*) AS AdministrationCount
FROM DrugAdministrations
GROUP BY PatientId;

-- Q7
SELECT w.WardId, w.WardName, COUNT(p.PatientId) AS PatientCount
FROM Wards w
LEFT JOIN Patients p ON w.WardId = p.WardId
GROUP BY w.WardId, w.WardName;

-- Q8
SELECT w.WardId, w.WardName, AVG(n.Salary) AS AverageNurseSalary
FROM Wards w
LEFT JOIN Nurses n ON w.WardId = n.WardId
GROUP BY w.WardId, w.WardName;

-- Q9
SELECT WardId, COUNT(*) AS PatientCount
FROM Patients
GROUP BY WardId
HAVING COUNT(*) > 3;

-- Q10
SELECT PatientId, COUNT(*) AS AdministrationCount
FROM DrugAdministrations
GROUP BY PatientId
HAVING COUNT(*) > 5;

-- Q11
SELECT ConsultantId, ConsultantName, Salary
FROM Consultants
WHERE Salary > (SELECT AVG(Salary) FROM Consultants);

-- Q12
SELECT NurseId, NurseName, Salary
FROM Nurses
WHERE Salary > (SELECT AVG(Salary) FROM Nurses);

-- Q13
SELECT PatientId, PatientName, WardId
FROM Patients
WHERE WardId = (
    SELECT TOP 1 WardId
    FROM Patients
    GROUP BY WardId
    ORDER BY COUNT(*) DESC
);

-- Q14
SELECT ConsultantId, ConsultantName, Salary
FROM Consultants
WHERE Salary = (SELECT MAX(Salary) FROM Consultants);

-- Q15
SELECT DISTINCT p.PatientId, p.PatientName
FROM Patients p
INNER JOIN DrugAdministrations da ON p.PatientId = da.PatientId;

-- Q16
SELECT p.PatientId, p.PatientName
FROM Patients p
LEFT JOIN DrugAdministrations da ON p.PatientId = da.PatientId
WHERE da.PatientId IS NULL;

-- Q17
SELECT p.PatientId, p.PatientName, COUNT(da.AdministrationId) AS AdministrationCount
FROM Patients p
LEFT JOIN DrugAdministrations da ON p.PatientId = da.PatientId
GROUP BY p.PatientId, p.PatientName;

-- Q18
SELECT p.PatientId, p.PatientName, COALESCE(SUM(da.Quantity), 0) AS TotalQuantity
FROM Patients p
LEFT JOIN DrugAdministrations da ON p.PatientId = da.PatientId
GROUP BY p.PatientId, p.PatientName;

-- Q19
SELECT c.ConsultantId, c.ConsultantName, c.Salary
FROM Consultants c
CROSS JOIN (
    SELECT AVG(Salary) AS AvgSalary
    FROM Consultants
) AS AvgTable
WHERE c.Salary > AvgTable.AvgSalary;

-- Q20
SELECT PatientId, SUM(Quantity) AS TotalQuantity
FROM DrugAdministrations
GROUP BY PatientId
HAVING SUM(Quantity) > (
    SELECT AVG(TotalQty)
    FROM (
        SELECT SUM(Quantity) AS TotalQty
        FROM DrugAdministrations
        GROUP BY PatientId
    ) AS PatientTotals
);

-- Q21
SELECT *
INTO PatientBackup
FROM Patients;

-- Q22
SELECT PatientId, PatientName, DateOfBirth
INTO BasicPatientInfo
FROM Patients;

-- Q23
SELECT ConsultantId, ConsultantName, Salary
INTO ConsultantSalaryReport
FROM Consultants;

-- Q24
SELECT p.PatientId, p.PatientName, w.WardName
INTO PatientWardReport
FROM Patients p
LEFT JOIN Wards w ON p.WardId = w.WardId;

-- Q25
SELECT p.PatientId, p.PatientName, c.ConsultantName
INTO PatientConsultantReport
FROM Patients p
LEFT JOIN Consultants c ON p.ConsultantId = c.ConsultantId;

-- Q26
SELECT *
INTO HighSalaryConsultants
FROM Consultants
WHERE Salary > 50000;

-- Q27
SELECT *
INTO YoungPatients
FROM Patients
WHERE DateOfBirth > '2000-01-01';

-- Q28
SELECT n.NurseId, n.NurseName, n.Salary, w.WardName
INTO HighSalaryNurseReport
FROM Nurses n
LEFT JOIN Wards w ON n.WardId = w.WardId
WHERE n.Salary > 30000;

-- Q29
SELECT w.WardId, w.WardName, COUNT(p.PatientId) AS PatientCount
INTO WardPatientSummary
FROM Wards w
LEFT JOIN Patients p ON w.WardId = p.WardId
GROUP BY w.WardId, w.WardName;

-- Q30
SELECT p.PatientId, p.PatientName, COALESCE(SUM(da.Quantity), 0) AS TotalQuantity
INTO PatientMedicationSummary
FROM Patients p
LEFT JOIN DrugAdministrations da ON p.PatientId = da.PatientId
GROUP BY p.PatientId, p.PatientName;

-- Q31
CREATE FUNCTION dbo.CalculatePatientAge (@DateOfBirth DATE)
RETURNS INT
AS
BEGIN
    RETURN DATEDIFF(YEAR, @DateOfBirth, GETDATE()) -
        CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, @DateOfBirth, GETDATE()), @DateOfBirth) > GETDATE() THEN 1
            ELSE 0
        END;
END;

-- Q32
CREATE FUNCTION dbo.CalculateAnnualSalary (@MonthlySalary DECIMAL(12,2))
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN @MonthlySalary * 12;
END;

-- Q33
CREATE FUNCTION dbo.CalculateMedicationCost (@Quantity INT, @UnitPrice DECIMAL(12,2))
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN @Quantity * @UnitPrice;
END;

-- Q34
CREATE FUNCTION dbo.GetPatientsByWard (@WardId INT)
RETURNS TABLE
AS
RETURN
(
    SELECT *
    FROM Patients
    WHERE WardId = @WardId
);

-- Q35
CREATE FUNCTION dbo.GetConsultantsByMinimumSalary (@MinSalary DECIMAL(12,2))
RETURNS TABLE
AS
RETURN
(
    SELECT *
    FROM Consultants
    WHERE Salary >= @MinSalary
);

-- Q36
CREATE FUNCTION dbo.GetPatientsWithWard (@WardId INT)
RETURNS TABLE
AS
RETURN
(
    SELECT p.*, w.WardName
    FROM Patients p
    LEFT JOIN Wards w ON p.WardId = w.WardId
    WHERE p.WardId = @WardId
);

-- Q37
CREATE FUNCTION dbo.GetPatientsWithAge (@MinAge INT)
RETURNS @Result TABLE
(
    PatientId INT,
    PatientName NVARCHAR(150),
    DateOfBirth DATE,
    Age INT,
    WardId INT
)
AS
BEGIN
    INSERT INTO @Result
    SELECT
        PatientId,
        PatientName,
        DateOfBirth,
        dbo.CalculatePatientAge(DateOfBirth) AS Age,
        WardId
    FROM Patients
    WHERE dbo.CalculatePatientAge(DateOfBirth) >= @MinAge;
    RETURN;
END;

-- Q38
CREATE FUNCTION dbo.GetPatientMedicationSummary (@PatientId INT)
RETURNS @Result TABLE
(
    PatientId INT,
    TotalQuantity INT,
    AdministrationCount INT
)
AS
BEGIN
    INSERT INTO @Result
    SELECT
        @PatientId,
        COALESCE(SUM(Quantity), 0),
        COUNT(AdministrationId)
    FROM DrugAdministrations
    WHERE PatientId = @PatientId;
    RETURN;
END;

-- Q39
CREATE FUNCTION dbo.ClassifyConsultantSalaries (@MinSalary DECIMAL(12,2))
RETURNS @Result TABLE
(
    ConsultantId INT,
    ConsultantName NVARCHAR(150),
    Salary DECIMAL(12,2),
    SalaryClass NVARCHAR(50)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT
        ConsultantId,
        ConsultantName,
        Salary,
        CASE
            WHEN Salary >= 80000 THEN 'High'
            WHEN Salary >= 50000 THEN 'Medium'
            ELSE 'Standard'
        END
    FROM Consultants
    WHERE Salary >= @MinSalary;
    RETURN;
END;

-- Q40
SELECT
    p.PatientId,
    p.PatientName,
    COUNT(da.AdministrationId) AS AdministrationCount,
    COALESCE(SUM(da.Quantity), 0) AS TotalQuantity,
    AVG(CAST(da.Quantity AS DECIMAL(12,2))) AS AverageQuantity
FROM Patients p
LEFT JOIN DrugAdministrations da ON p.PatientId = da.PatientId
GROUP BY p.PatientId, p.PatientName;

-- Q41
SELECT w.WardId, w.WardName, COUNT(p.PatientId) AS PatientCount
FROM Wards w
LEFT JOIN Patients p ON w.WardId = p.WardId
GROUP BY w.WardId, w.WardName
HAVING COUNT(p.PatientId) > (
    SELECT AVG(CAST(Cnt AS DECIMAL(12,2)))
    FROM (
        SELECT COUNT(PatientId) AS Cnt
        FROM Wards w2
        LEFT JOIN Patients p2 ON w2.WardId = p2.WardId
        GROUP BY w2.WardId
    ) AS WardCounts
);

-- Q42
SELECT p.PatientId, p.PatientName, COUNT(da.AdministrationId) AS AdministrationCount
INTO HighActivityPatientReport
FROM Patients p
INNER JOIN DrugAdministrations da ON p.PatientId = da.PatientId
GROUP BY p.PatientId, p.PatientName
HAVING COUNT(da.AdministrationId) > 5;

-- Q43
SELECT
    ConsultantName,
    Salary AS MonthlySalary,
    dbo.CalculateAnnualSalary(Salary) AS AnnualSalary
INTO ConsultantAnnualSalaryReport
FROM Consultants;

-- Q44
SELECT *
FROM dbo.GetConsultantsByMinimumSalary(50000)
WHERE ConsultantName LIKE 'A%';

-- Q45
SELECT *
FROM dbo.GetPatientsWithAge(30)
ORDER BY Age DESC;

-- Q46
SELECT
    p.PatientId,
    p.PatientName,
    w.WardName,
    dbo.CalculatePatientAge(p.DateOfBirth) AS Age,
    COUNT(da.AdministrationId) AS AdministrationCount,
    COALESCE(SUM(da.Quantity), 0) AS TotalQuantity
FROM Patients p
LEFT JOIN Wards w ON p.WardId = w.WardId
LEFT JOIN DrugAdministrations da ON p.PatientId = da.PatientId
GROUP BY p.PatientId, p.PatientName, w.WardName, p.DateOfBirth;
