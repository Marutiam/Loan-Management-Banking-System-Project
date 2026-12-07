USE LMS;
GO

/* Sample master data. Run once after table creation. */

DELETE FROM Branch


INSERT INTO Bank (BankID, BankName)
VALUES ('100', N' TECHM BANK')


INSERT INTO Branch (BranchID,Bankid, BranchName, City)
VALUES ('10','35', N'Bengaluru Main Branch', N'Bengaluru'),
       ('20','35', N'Hukkeri Branch', N'Hukkeri'),
       ('30','35', N'Belagavi Branch', N'Belagavi'),
       ('40','35', N'Gokak Branch', N'Gokak'),
       ('50','35', N'Chikodi Branch', N'Chikodi'),
       ('60','35', N'Sankeshwar Branch', N'Sankeshwar'),
       ('70','35', N'Raybag Branch', N'Raybag')

INSERT INTO User_Det (BranchID,EmployeeID,USerID, FullName, RoleID,Createdby)
VALUES ('10','EMP10','CUST101','Anil','CREDIT','SYS'),
       ('20','EMP20','CUST201','Sunita','CREDIT','SYS'),
       ('30','EMP30','CUST301','Ravi','CREDIT','SYS'),
       ('40','EMP40','CUST401','Raju','CREDIT','SYS'),
       ('50','EMP50','CUST501','santhosh','CREDIT','SYS'),
       ('60','EMP60','CUST601','ram','CREDIT','SYS'),
       ('70','EMP70','CUST701','rohith','CREDIT','SYS')

INSERT INTO masterdata.Customer
(CustomerCode, FirstName, LastName, DateOfBirth, MobileNumber, Email, PAN, KYCStatus)
VALUES
('CUST0001', N'Anil', N'Kumar', '1992-04-15', '9000000001', 'anil@example.com', 'ABCDE1234F', 'VERIFIED'),
('CUST0002', N'Sunita', N'Patil', '1990-08-21', '9000000002', 'sunita@example.com', 'PQRSX5678L', 'VERIFIED');

INSERT INTO banking.Account (AccountNumber, CustomerID, BranchID, AccountType, LedgerBalance)
SELECT 'SB10000001', c.CustomerID, b.BranchID, 'SAVINGS', 250000
FROM masterdata.Customer c CROSS JOIN masterdata.Branch b
WHERE c.CustomerCode = 'CUST0001' AND b.BranchCode = 'BLR001';

INSERT INTO banking.Account (AccountNumber, CustomerID, BranchID, AccountType, LedgerBalance)
SELECT 'SB10000002', c.CustomerID, b.BranchID, 'SAVINGS', 180000
FROM masterdata.Customer c CROSS JOIN masterdata.Branch b
WHERE c.CustomerCode = 'CUST0002' AND b.BranchCode = 'PUN001';

INSERT INTO lending.LoanProduct
(ProductCode, ProductName, AnnualInterestRate, MinimumAmount, MaximumAmount, MinimumTenureMonths, MaximumTenureMonths)
VALUES
('PL001', N'Personal Loan', 0.120000, 10000, 1000000, 6, 60),
('BL001', N'Business Loan', 0.145000, 50000, 5000000, 12, 84);
GO
