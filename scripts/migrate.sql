-- 1. Create Schema (Idempotent)

-- Create Contacts table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Contacts]'))
BEGIN
    CREATE TABLE Contacts (
        Id INT PRIMARY KEY IDENTITY(1,1),
        TenantId NVARCHAR(50) NOT NULL,
        LastActivityAt DATETIME NULL
    );
END

-- Create crmActivity table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[crmActivity]'))
BEGIN
    CREATE TABLE crmActivity (
        Id INT PRIMARY KEY IDENTITY(1,1),
        TenantId NVARCHAR(50) NOT NULL,
        ContactId INT NOT NULL,
        RequestKey NVARCHAR(100) NOT NULL,
        Title NVARCHAR(200) NOT NULL,
        CreatedAt DATETIME NOT NULL,
        LastActivityAt DATETIME NULL
    );
END

-- Create Outbox table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Outbox]'))
BEGIN
    CREATE TABLE Outbox (
        Id INT PRIMARY KEY IDENTITY(1,1),
        CrmActivityId INT NOT NULL UNIQUE,
        MessageType NVARCHAR(50) NOT NULL,
        Payload NVARCHAR(MAX) NOT NULL,
        CreatedAt DATETIME NOT NULL,
        Status NVARCHAR(50) NOT NULL DEFAULT 'Pending',
        RetryCount INT NOT NULL DEFAULT 0,
        LockedUntil DATETIME NULL
    );
END

-- Create NotificationTracking table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[NotificationTracking]'))
BEGIN
    CREATE TABLE NotificationTracking (
        Id INT PRIMARY KEY IDENTITY(1,1),
        CrmActivityId INT NOT NULL,
        MessageId NVARCHAR(255),
        Status NVARCHAR(50),
        LastProcessedAt DATETIME,
        ErrorMessage NVARCHAR(MAX)
    );
END

-- Create BackfillStatus table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[BackfillStatus]'))
BEGIN
    CREATE TABLE BackfillStatus (
        Id INT PRIMARY KEY IDENTITY(1,1),
        ProcessName NVARCHAR(100) NOT NULL,
        LastProcessedId INT NOT NULL,
        LastUpdated DATETIME NOT NULL
    );
END

-- 2. Add Unique Constraint for Idempotency
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Tenant_RequestKey' AND object_id = OBJECT_ID(N'[dbo].[crmActivity]'))
BEGIN
    CREATE UNIQUE INDEX IX_Tenant_RequestKey ON crmActivity (TenantId, RequestKey);
END