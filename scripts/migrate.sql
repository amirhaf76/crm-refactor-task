-- 1. Create Schema (Idempotent)
IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'Outbox')
BEGIN
    CREATE TABLE Outbox (
        Id INT PRIMARY KEY IDENTITY(1,1),
        CrmActivityId INT NOT NULL,
        MessageType NVARCHAR(50) NOT NULL,
        Payload NVARCHAR(MAX) NOT NULL,
        CreatedAt DATETIME NOT NULL,
        IsProcessed BIT NOT NULL DEFAULT 0,
        RetryCount INT NOT NULL DEFAULT 0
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
