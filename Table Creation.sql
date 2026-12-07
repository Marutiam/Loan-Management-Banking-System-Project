
IF DB_ID ('LMS') IS NULL
BEGIN 
  CREATE DATABASE LMS
END

USE LMS;
GO

/* MASTER DATA */

CREATE TABLE Bank
(
  BankID   Int CONSTRAINT PK_Bank PRIMARY KEY,
  BankName NVARCHAR(100)

)

CREATE TABLE Branch
(
    BranchID       INT   CONSTRAINT PK_Branch PRIMARY KEY,
    BranchName     nvarchar(100) NOT NULL,
    BankID         INT NOT NULL,
    City           nvarchar(60)  NOT NULL,
    BranchStatusID NVARCHAR(10)  NOT NULL CONSTRAINT DF_Branch_BranchStatus DEFAULT ('A'),
    Createdby      NVARCHAR(50)  NOT NULL CONSTRAINT DF_Branch_Createdby DEFAULT 'SYS',
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_Branch_CreatedAt DEFAULT (GETDATE()),
    ModifiedOn     SMALLDATETIME,
    ModifyBy       NVARCHAR(50) 
);
GO


CREATE TABLE User_Det
(
    EmployeeID     NVARCHAR(20) CONSTRAINT PK_Employee PRIMARY KEY,
    BranchID       int NOT NULL,
    UserID         varchar(20) NOT NULL CONSTRAINT UQ_Employee_EmployeeCode UNIQUE,
    FullName       nvarchar(120) NOT NULL,
    RoleID         nvarchar(60) NOT NULL,
    UserStatus     NVARCHAR(10) NOT NULL CONSTRAINT DF_Employee_IsActive DEFAULT ('A'),
    Createdby      NVARCHAR(50)  NOT NULL,
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_User_Det_CreatedAt DEFAULT (GETDATE()),
    ModifiedOn     SMALLDATETIME,
    ModifyBy       NVARCHAR(50),
    CONSTRAINT FK_User_Branch FOREIGN KEY (BranchID) REFERENCES Branch(BranchID)
);
GO

CREATE TABLE Customer
(
    CustomerID     bigint IDENTITY(1,1) CONSTRAINT PK_Customer PRIMARY KEY,
    BranchID       int NOT NULL,
    EmployeeID     NVARCHAR(20) ,
    Customertype   varchar(10) NOT NULL CONSTRAINT UQ_Customer_CustomerCode UNIQUE,
    FirstName      nvarchar(80) NOT NULL,
    LastName       nvarchar(80) NULL,
    DateOfBirth    date NULL,
    MobileNumber   varchar(15) NOT NULL,
    Email          varchar(254) NULL,
    Aadhar         varchar(15) NULL,
    PAN            varchar(10) NULL,
    KYCStatus      varchar(20) NOT NULL CONSTRAINT DF_Customer_KYCStatus DEFAULT ('PEN'),
    ClientStatusID NVARCHAR(10) NOT NULL CONSTRAINT DF_Customer_IsActive DEFAULT ('A'),
    Createdby      NVARCHAR(50)  NOT NULL,
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_Customer_CreatedAt DEFAULT (GETDATE()),
    ModifiedOn     SMALLDATETIME,
    ModifyBy       NVARCHAR(50),
    CONSTRAINT CK_Customer_KYCStatus CHECK (KYCStatus IN ('PEN','COM','SNT')),
    CONSTRAINT  F_Customer_EmployeeID  FOREIGN KEY(EmployeeID) REFERENCES User_Det(EmployeeID)
);
GO

/* BANKING */
CREATE TABLE CustomerbankAccount
(
    REFID           bigint IDENTITY(1,1),
    BankAccountID   varchar(90) NOT NULL CONSTRAINT PK_Account PRIMARY KEY,
    CustomerID      bigint NOT NULL,
    BranchID        int NOT NULL,
    AccountType     varchar(20) NOT NULL,
    Bankname        NVARCHAR(90) NOT NULL,
    CurrencyCode    char(3) NOT NULL CONSTRAINT DF_Account_Currency DEFAULT ('INR'),
    LedgerBalance   decimal(19,4) NOT NULL CONSTRAINT DF_Account_LedgerBalance DEFAULT (0),
    AccountStatus   varchar(20) NOT NULL CONSTRAINT DF_Account_Status DEFAULT ('A'),
    Createdby      NVARCHAR(50)  NOT NULL,
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_Customerbank_CreatedAt DEFAULT (GETDATE()),
    CONSTRAINT FK_Account_Customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT FK_Account_Branch FOREIGN KEY (BranchID) REFERENCES Branch(BranchID),
    CONSTRAINT CK_Account_Type CHECK (AccountType IN ('SAVINGS','CURRENT')),
    CONSTRAINT CK_Account_Balance CHECK (LedgerBalance >= 0),
    CONSTRAINT CK_Account_Status CHECK (AccountStatus IN ('A','D','C'))
);
GO

--CREATE TABLE AccountTransaction
--(
--    AccountTransactionID bigint IDENTITY(1,1) CONSTRAINT PK_AccountTransaction PRIMARY KEY,
--    AccountID            bigint NOT NULL,
--    TransactionReference varchar(40) NOT NULL CONSTRAINT UQ_AccountTransaction_Reference UNIQUE,
--    TransactionType varchar(20) NOT NULL,
--    Amount          decimal(19,4) NOT NULL,
--    TransactionDate datetime2(0) NOT NULL CONSTRAINT DF_AccountTransaction_Date DEFAULT (SYSUTCDATETIME()),
--    Description     nvarchar(250) NULL,
--    CONSTRAINT FK_AccountTransaction_Account FOREIGN KEY (AccountID) REFERENCES Account(AccountID),
--    CONSTRAINT CK_AccountTransaction_Type CHECK (TransactionType IN ('DEPOSIT','WITHDRAWAL','DISBURSEMENT','REPAYMENT','REVERSAL')),
--    CONSTRAINT CK_AccountTransaction_Amount CHECK (Amount > 0)
--);
--GO

/* LENDING */
CREATE TABLE LoanProduct
(
    LoanProductID  int IDENTITY(1,1) CONSTRAINT PK_LoanProduct PRIMARY KEY,
    ProductCode    varchar(20) NOT NULL CONSTRAINT UQ_LoanProduct_Code UNIQUE,
    ProductName    nvarchar(100) NOT NULL,
    AnnualInterestRate decimal(9,6) NOT NULL,
    MinimumAmount  MONEY NOT NULL,
    MaximumAmount  MONEY NOT NULL,
    MinimumTenureMonths smallint NOT NULL,
    MaximumTenureMonths smallint NOT NULL,
    ProductStatus    varchar(10) NOT NULL CONSTRAINT DF_LoanProduct_Active DEFAULT ('A'),
    Createdby      NVARCHAR(50)  NOT NULL,
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_product_CreatedAt DEFAULT (GETDATE()),
    ModifiedOn     SMALLDATETIME,
    ModifyBy       NVARCHAR(50),
    CONSTRAINT CK_LoanProduct_Rate   CHECK (AnnualInterestRate >= 0),
    CONSTRAINT CK_LoanProduct_ProductStatus  CHECK (ProductStatus IN ('A','C')),
    CONSTRAINT CK_LoanProduct_Amount CHECK (MinimumAmount > 0 AND MaximumAmount >= MinimumAmount),
    CONSTRAINT CK_LoanProduct_Tenure CHECK (MinimumTenureMonths > 0 AND MaximumTenureMonths >= MinimumTenureMonths)
);
GO

CREATE TABLE LoanApplication
(
    ApplicationID varchar(30) NOT NULL CONSTRAINT PK_LoanApplication PRIMARY KEY,
    BranchID        int NOT NULL,
    CustomerID      bigint NOT NULL,
    LoanProductID   int NOT NULL,
    Amount MONEY NOT NULL,
    Tenure smallint NOT NULL,
    ApplicationDate date NOT NULL CONSTRAINT DF_LoanApplication_Date DEFAULT (CONVERT(date, GETDATE())),
    ApplicationStatus varchar(20) NOT NULL CONSTRAINT DF_LoanApplication_Status DEFAULT ('SUBMITTED'),
    Createdby      NVARCHAR(20)  NOT NULL,
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_loaapp_CreatedAt DEFAULT (GETDATE()),
    ModifiedOn     SMALLDATETIME,
    ModifyBy       NVARCHAR(50),
    CONSTRAINT FK_LoanApplication_Customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT FK_LoanApplication_Product FOREIGN KEY (LoanProductID) REFERENCES LoanProduct(LoanProductID),
    CONSTRAINT FK_LoanApplication_Employee FOREIGN KEY (Createdby) REFERENCES User_Det(EmployeeID),
    CONSTRAINT CK_LoanApplication_Amount CHECK (Amount > 0),
    CONSTRAINT CK_LoanApplication_Tenure CHECK (Tenure > 0),
    CONSTRAINT CK_LoanApplication_Status CHECK (ApplicationStatus IN ('SUBMITTED','PENDING','APPROVED','REJECTED','CANCELLED'))
);
GO

CREATE TABLE LoanApproval
(
    ApplicationID varchar(30) NOT NULL CONSTRAINT PK_LoanApproval PRIMARY KEY,
    BranchID        int NOT NULL,
    Amount MONEY NOT NULL,
    Status varchar(20) NOT NULL,
    Remarks nvarchar(500) NULL,
    Createdby      NVARCHAR(20)  NOT NULL,
    Createdon      SMALLDATETIME NOT NULL CONSTRAINT DF_LoanApr_CreatedAt DEFAULT (GETDATE()),
    ModifiedOn     SMALLDATETIME,
    ModifyBy       NVARCHAR(50),
    CONSTRAINT FK_LoanApproval_Application FOREIGN KEY (ApplicationID) REFERENCES LoanApplication(ApplicationID),
    CONSTRAINT FK_LoanApproval_Employee FOREIGN KEY (Createdby) REFERENCES User_Det(EmployeeID),
    CONSTRAINT CK_LoanApproval_Decision CHECK (Status IN ('APPROVED','PENDING','REJECTED'))
);
GO

--ALTER TABLE lending.LoanApproval
--ADD ApplicationNumber varchar(30) NOT NULL CONSTRAINT UQ_LoanApproval_Number UNIQUE
--  CONSTRAINT FK_LoanApproval_Application1 FOREIGN KEY (ApplicationNumber) REFERENCES lending.LoanApplication(ApplicationNumber)

--ALTER TABLE lending.Loan
--ADD ApplicationNumber varchar(30) NOT NULL CONSTRAINT UQ_Loan_Number UNIQUE
--  CONSTRAINT FK_Loan_Application1 FOREIGN KEY (ApplicationNumber) REFERENCES lending.LoanApplication(ApplicationNumber)




CREATE TABLE Loan
(
    AccountID             varchar(30) CONSTRAINT PK_Loan PRIMARY KEY,
    ApplicationID         varchar(30) NOT NULL,
    BranchID              int NOT NULL,
    CustomerID            bigint NOT NULL,
    LoanProductID         int NOT NULL,
    DisbursementAccountID varchar(90),
    PrincipalAmount       decimal(19,4) NOT NULL,
    AnnualInterestRate    decimal(9,6) NOT NULL,
    TenureMonths          smallint NOT NULL,
    DisbursementDate      date NOT NULL,
    MaturityDate          date NOT NULL,
    OutstandingPrincipal  decimal(19,4) NOT NULL,
    OutstandingInterest   decimal(19,4) NOT NULL,
    LoanStatus            varchar(20) NOT NULL CONSTRAINT DF_Loan_Status DEFAULT ('A'),
    Createdby             NVARCHAR(20)  NOT NULL,
    Createdon             SMALLDATETIME NOT NULL CONSTRAINT DF_Loan_CreatedAt DEFAULT (GETDATE()),
    ClosedOn              SMALLDATETIME,
    ClosedBy              NVARCHAR(50),
    ModifiedOn            SMALLDATETIME,
    ModifyBy              NVARCHAR(50),
    CONSTRAINT FK_Loan_Application FOREIGN KEY (ApplicationID) REFERENCES LoanApplication(ApplicationID),
    CONSTRAINT FK_Loan_Customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT FK_Loan_Product FOREIGN KEY (LoanProductID) REFERENCES LoanProduct(LoanProductID),
    CONSTRAINT FK_Loan_Account FOREIGN KEY (DisbursementAccountID) REFERENCES CustomerbankAccount(bankAccountID),
    CONSTRAINT CK_Loan_Principal CHECK (PrincipalAmount > 0),
    CONSTRAINT CK_Loan_Rate CHECK (AnnualInterestRate >= 0),
    CONSTRAINT CK_Loan_Tenure CHECK (TenureMonths > 0),
    CONSTRAINT CK_Loan_Outstanding CHECK (OutstandingPrincipal >= 0 AND OutstandingPrincipal <= PrincipalAmount),
    CONSTRAINT CK_Loan_Dates CHECK (MaturityDate >= DisbursementDate),
    CONSTRAINT CK_Loan_Status CHECK (LoanStatus IN ('A','N','C','W','F','P'))
);
GO

CREATE TABLE LoanSchedule
(
    AccountID         varchar(30) CONSTRAINT PK_LoanSched PRIMARY KEY,
    BranchID          int NOT NULL,
    InstallmentNumber smallint NOT NULL,
    DueDate           date NOT NULL,
    InterestRate      decimal(9,6) NOT NULL,
    Principalbalance  MONEY NOT NULL,
    PrincipalDue      MONEY NOT NULL,
    InterestDue       MONEY NOT NULL,
    InstallmentAmount  AS (PrincipalDue + InterestDue) PERSISTED,
    PrincipalPaid      MONEY NOT NULL CONSTRAINT DF_LoanSchedule_PrincipalPaid DEFAULT (0),
    InterestPaid       MONEY NOT NULL CONSTRAINT DF_LoanSchedule_InterestPaid DEFAULT (0),
    ScheduleStatus     varchar(20) NOT NULL CONSTRAINT DF_LoanSchedule_Status DEFAULT ('PENDING'),
    Createdby          NVARCHAR(20)  NOT NULL,
    Createdon          SMALLDATETIME NOT NULL CONSTRAINT DF_LoanSchedule_CreatedAt DEFAULT (GETDATE()),
    Trxdate            SMALLDATETIME,
    ModifiedOn         SMALLDATETIME,
    ModifyBy           NVARCHAR(50),
    CONSTRAINT FK_LoanSchedule_Loan FOREIGN KEY (AccountID) REFERENCES Loan(AccountID),
    CONSTRAINT UQ_LoanSchedule_Installment UNIQUE (AccountID,InstallmentNumber),
    CONSTRAINT CK_LoanSchedule_Amounts CHECK (Principalbalance >= 0 AND PrincipalDue >= 0 AND InterestDue >= 0 AND PrincipalPaid >= 0 AND InterestPaid >= 0),
    CONSTRAINT CK_LoanSchedule_Status CHECK (ScheduleStatus IN ('PENDING','PARTIAL','PAID','OVERDUE'))
);
GO

CREATE TABLE LoanStatusHistory
(
    AccountID       varchar(30) CONSTRAINT PK_Loanschis PRIMARY KEY,
    BranchID        int NOT NULL,
    OldStatus       varchar(20) NULL,
    NewStatus       varchar(20) NOT NULL,
    ChangedAt       datetime2(0) NOT NULL CONSTRAINT DF_LoanStatusHistory_Date DEFAULT (SYSUTCDATETIME()),
    ChangedBy       nvarchar(100) NOT NULL,
    Reason          nvarchar(500) NULL,
    CONSTRAINT FK_LoanStatusHistory_Loan FOREIGN KEY (AccountID) REFERENCES Loan(AccountID)
);
GO

/* AUDIT */
CREATE TABLE AuditLog
(
    AuditLogID      bigint IDENTITY(1,1) CONSTRAINT PK_AuditLog PRIMARY KEY,
    SchemaName      sysname NOT NULL,
    TableName       sysname NOT NULL,
    RecordKey       nvarchar(200) NOT NULL,
    ActionType      varchar(10) NOT NULL,
    ChangedBy       nvarchar(128) NOT NULL CONSTRAINT DF_AuditLog_User DEFAULT ('SYS'),
    ChangedAt       datetime2(0) NOT NULL CONSTRAINT DF_AuditLog_Date DEFAULT (SYSUTCDATETIME()),
    OldValue        nvarchar(max) NULL,
    NewValue        nvarchar(max) NULL,
    CONSTRAINT CK_AuditLog_Action CHECK (ActionType IN ('INSERT','UPDATE','DELETE'))
);
GO

CREATE TABLE ErrorLog
(
    ErrorLogID      bigint IDENTITY(1,1) CONSTRAINT PK_ErrorLog PRIMARY KEY,
    ErrorNumber     int NULL,
    ErrorSeverity  int NULL,
    ErrorState      int NULL,
    ErrorProcedure  nvarchar(128) NULL,
    ErrorLine       int NULL,
    ErrorMessage    nvarchar(4000) NOT NULL,
    LoggedAt        datetime2(0) NOT NULL CONSTRAINT DF_ErrorLog_Date DEFAULT (SYSUTCDATETIME()),
    LoggedBy        nvarchar(128) NOT NULL CONSTRAINT DF_ErrorLog_User DEFAULT 'SYS'
);
GO

--ALTER TABLE audit.ErrorLog
--ADD  CONSTRAINT DF_ErrorLog_User DEFAULT'SYS'  FOR LoggedBy

---------------------------------ADVANCE PART---------------------------
/*

/* COLLECTIONS */
CREATE TABLE Repayment
(
    RepaymentID     bigint IDENTITY(1,1) CONSTRAINT PK_Repayment PRIMARY KEY,
    LoanID          bigint NOT NULL,
    PaymentReference varchar(40) NOT NULL CONSTRAINT UQ_Repayment_Reference UNIQUE,
    PaymentDate     datetime2(0) NOT NULL CONSTRAINT DF_Repayment_Date DEFAULT (SYSUTCDATETIME()),
    Amount          decimal(19,4) NOT NULL,
    PaymentMode     varchar(20) NOT NULL,
    RepaymentStatus varchar(20) NOT NULL CONSTRAINT DF_Repayment_Status DEFAULT ('RECEIVED'),
    CONSTRAINT FK_Repayment_Loan FOREIGN KEY (LoanID) REFERENCES lending.Loan(LoanID),
    CONSTRAINT CK_Repayment_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Repayment_Mode CHECK (PaymentMode IN ('CASH','BANK_TRANSFER','UPI','NACH','CHEQUE')),
    CONSTRAINT CK_Repayment_Status CHECK (RepaymentStatus IN ('RECEIVED','ALLOCATED','FAILED','REVERSED'))
);
GO

CREATE TABLE RepaymentAllocation
(
    RepaymentAllocationID bigint IDENTITY(1,1) CONSTRAINT PK_RepaymentAllocation PRIMARY KEY,
    RepaymentID     bigint NOT NULL,
    LoanScheduleID  bigint NOT NULL,
    PrincipalAllocated decimal(19,4) NOT NULL CONSTRAINT DF_Allocation_Principal DEFAULT (0),
    InterestAllocated decimal(19,4) NOT NULL CONSTRAINT DF_Allocation_Interest DEFAULT (0),
    PenaltyAllocated decimal(19,4) NOT NULL CONSTRAINT DF_Allocation_Penalty DEFAULT (0),
    AllocatedAt     datetime2(0) NOT NULL CONSTRAINT DF_Allocation_Date DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_Allocation_Repayment FOREIGN KEY (RepaymentID) REFERENCES collections.Repayment(RepaymentID),
    CONSTRAINT FK_Allocation_Schedule FOREIGN KEY (LoanScheduleID) REFERENCES lending.LoanSchedule(LoanScheduleID),
    CONSTRAINT CK_Allocation_Amounts CHECK (PrincipalAllocated >= 0 AND InterestAllocated >= 0 AND PenaltyAllocated >= 0)
);
GO

*/