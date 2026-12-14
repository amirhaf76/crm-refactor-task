-- Ensure core tables exist (for sanity check, but migrate.sql handles this)
-- No action needed here as and the migrate.sql already handles creation.

-- Populate Contacts
-- We assume IDs 1, 2, and 3 belong to these tenants.
INSERT INTO Contacts (Id, TenantId, LastActivityAt) VALUES (1, 'Tenant1', '2023-01-01')
INSERT INTO Contacts (Id, TenantId, LastActivityAt) VALUES (2, 'Tenant1', '2023-01-02')
INSERT INTO Contacts (Id, TenantId, LastActivityAt) VALUES (3, 'Tenant2', '2023-01-01')
ON EXISTING DO NOTHING; -- Note: T-SQL doesn't have ON EXISTING DO NOTHING, we assume migrate.sql ran.

-- Populate CrmActivities
DECLARE @Act1Id INT;
INSERT INTO crmActivity (TenantId, ContactId, RequestKey, Title, CreatedAt, LastActivityAt)
VALUES ('Tenant1', 1, 'Key1', 'Activity 1', GETDATE(), GETDATE());
SET @Act1Id = SCOPE_IDENTITY();

INSERT INTO crmActivity (TenantId, ContactId, RequestKey, Title, CreatedAt, LastActivityAt)
VALUES ('Tenant1', 2, 'Key2', 'Activity 2', GETDATE(), GETDATE());

-- This should fail due to the unique constraint on (TenantId, RequestKey)
BEGIN TRY
    INSERT INTO crmActivity (TenantId, ContactId, RequestKey, Title, CreatedAt, LastActivityAt)
    VALUES ('Tenant1', 1, 'Key1', 'Collision Activity', GETDATE(), GETDATE());
END TRY
BEGIN CATCH
    PRINT 'Caught expected collision: ' + ERROR_MESSAGE();
END CATCH

INSERT INTO crmActivity (TenantId, ContactId, RequestKey, Title, CreatedAt, LastActivityAt)
VALUES ('Tenant2', 3, 'Key1', 'Activity 4', GETDATE(), GETDATE());

-- Populate BackfillStatus
IF NOT EXISTS (SELECT 1 FROM BackfillStatus WHERE ProcessName = 'MainBackfill')
BEGIN
    INSERT INTO BackfillStatus (ProcessName, LastProcessedId, LastUpdated)
    VALUES ('MainBackfill', 0, GETDATE());
END

-- Populate Outbox
INSERT INTO Outbox (CrmActivityId, MessageType, Payload, CreatedAt, Status, RetryCount)
VALUES (@Act1Id, 'Notification', 'Payload for Activity 1', GETDATE(), 'Pending', 0);

-- Also add a few pre-existing entries with dummy activity IDs
INSERT INTO Outbox (CrmActivityId, MessageType, Payload, CreatedAt, Status, RetryCount)
VALUES (999, 'System', 'System Entry', GETDATE(), 'Completed', 0);
