-- 1. Create Schema (Idempotent)

IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'Contacts')
BEGIN
    CREATE TABLE Contacts (
        Id INT PRIMARY KEY IDENTITY(1,1),
        TenantId NVARCHAR(50) NOT NULL,
        LastActivityAt DATETIME NULL
    );
END

IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'crmActivity')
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

IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'Outbox')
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

IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'NotificationTracking')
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

-- 2. Add Unique Constraint for Idempotency
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Tenant_RequestKey' AND object_id = OBJECT_ID('crmActivity'))
BEGIN
    CREATE UNIQUE INDEX IX_Tenant_RequestKey ON crmActivity (TenantId, RequestKey);
END