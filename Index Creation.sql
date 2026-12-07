USE LMS;
GO

/* Indexes for common lookup, join and reporting patterns. */
CREATE INDEX IX_User_BranchID 
ON User_Det(EmployeeID,BranchID) 
INCLUDE ( FullName, RoleID);


CREATE INDEX IX_Customer_BranchID 
ON Customer(CustomerID,BranchID) 
INCLUDE ( FirstName, Aadhar);

CREATE INDEX IX_Account_CustomerID_Status 
ON CustomerbankAccount(CustomerID, AccountStatus) 
INCLUDE (BankAccountID, LedgerBalance);

--CREATE INDEX IX_AccountTransaction_Account_Date 
--ON banking.AccountTransaction(AccountID, TransactionDate DESC) 
--INCLUDE (Amount, TransactionType);


CREATE INDEX IX_LoanApplication_Customer_Status 
ON LoanApplication(CustomerID, ApplicationStatus, ApplicationDate DESC);

CREATE INDEX IX_Loan_Customer_Status 
ON Loan(CustomerID, LoanStatus) 
INCLUDE (AccountID, OutstandingPrincipal, MaturityDate);

CREATE INDEX IX_LoanSchedule_Loan_DueDate 
ON LoanSchedule(AccountID,BranchID) 
INCLUDE (DueDate,InstallmentAmount, PrincipalPaid, InterestPaid, ScheduleStatus);


--CREATE INDEX IX_Repayment_Loan_PaymentDate 
--ON collections.Repayment(LoanID, PaymentDate DESC) 
--INCLUDE (Amount, RepaymentStatus);

CREATE INDEX IX_AuditLog_Table_ChangedAt 
ON AuditLog(SchemaName, TableName, ChangedAt DESC);
GO
