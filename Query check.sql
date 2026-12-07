USE LMS;
GO

/* 1. Check tables and schemas */
SELECT s.name AS SchemaName, t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
ORDER BY s.name, t.name;


SELECT * FROM Bank
SELECT * FROM Branch
SELECT * FROM User_Det

SELECT * FROM Customer
SELECT * FROM CustomerbankAccount
SELECT * FROM ErrorLog
SELECT * FROM Loan
SELECT * FROM LoanApplication
SELECT * FROM LoanApproval
SELECT * FROM LoanProduct
SELECT * FROM LoanSchedule
SELECT * FROM LoanStatusHistory



SELECT * FROM AuditLog