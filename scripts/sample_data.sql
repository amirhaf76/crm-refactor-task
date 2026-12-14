-- Ensure core tables exist (in case migrate.sql is a partial migration)
IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'Contacts')
BEGIN
    CREATE TABLE Contacts (
        Id INT PRIMARY KEY IDENTITY(1,1),
        TenantId NVARCHAR(100),
        LastActivityAt DATETIME
    );
END

IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'crmActivity')
BEGIN
    CREATE TABLE crmActivity (
        Id INT PRIMARY KEY IDENTITY(1,1),
        TenantId NVARCHAR(100),
        RequestKey NVARCHAR(100),
        Description NVARCHAR(MAX),
        CreatedAt DATETIME,
        LastActivityAt DATETIME
    );
    CREATE UNIQUE INDEX IX_Tenant_RequestKey ON crmActivity (TenantId, RequestKey);
END

-- Populate Contacts
INSERT INTO Contacts (TenantId, LastActivityAt) VALUES ('Tenant1', '2023-01-01');
INSERT INTO Contacts (TenantId, LastActivityAt) VALUES ('Tenant1', '2023-01-02');
INSERT INTO Contacts (TenantId, LastActivityAt) VALUES ('Tenant2', '2023-01-01');

-- Populate CrmActivities
-- We use a variable to capture IDs for Outbox population
DECLARE @Act1Id INT;
INSERT INTO crmActivity (TenantId, RequestKey, Description, CreatedAt, LastActivityAt)
VALUES ('Tenant1', 'Key1', 'Description 1', GETDATE(), GETDATE());
SET @Act1Id = SCOPE_IDENTITY();

INSERT INTO crmActivity (TenantId, RequestKey, Description, CreatedAt, LastActivityAt)
VALUES ('Tenant1', 'Key2', 'Description 2', GETDATE(), GETDATE());

-- This should fail due to the unique constraint on (TenantId, RequestKey)
-- We wrap it in a block to prevent it from stopping the whole script if we want it to continue
BEGIN TRY
    INSERT INTO crmActivity (TenantId, RequestKey, Description, CreatedAt, LastActivityAt)
    VALUES ('Tenant1', 'Key1', 'Collision Activity', GETDATE(), GETDATE());
END TRY
BEGIN CATCH
    PRINT 'Caught expected collision: ' + ERROR_MESSAGE();
END CATCH

INSERT INTO crmActivity (TenantId, RequestKey, Description, CreatedAt, LastActivityAt)
VALUES ('Tenant2', 'Key1', 'Description 4', GETDATE(), GETDATE());

-- Populate BackfillStatus
IF NOT EXISTS (SELECT 1 FROM BackfillStatus WHERE ProcessName = 'MainBackfill')
BEGIN
    INSERT INTO BackfillStatus (ProcessName, LastProcessedId, LastUpdated)
    VALUES ('MainBackfill', 0, GETDATE());
END

-- Populate Outbox
INSERT INTO Outbox (CrmActivityId, MessageType, Payload, CreatedAt, IsProcessed, RetryCount)
VALUES (@Act1Id, 'Notification', 'Payload for Activity 1', GETDATE(), 0, 0);

-- Also add a few pre-existing entries with dummy activity IDs
INSERT INTO Outbox (CrmActivityId, MessageType, Payload, CreatedAt, IsProcessed, RetryCount)
VALUES (999, 'System', 'System Entry', GETDATE(), 1, 0);
