-- Create a table to track backfill progress
IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'BackfillStatus')
BEGIN
    CREATE TABLE BackfillStatus (
        Id INT PRIMARY KEY IDENTITY(1,1),
        ProcessName NVARCHAR(100) NOT NULL,
        LastProcessedId INT NOT NULL,
        LastUpdated DATETIME NOT NULL
    );
END

-- Initialize if empty
IF NOT EXISTS (SELECT 1 FROM BackfillStatus WHERE ProcessName = 'MainBackfill')
BEGIN
    INSERT INTO BackfillStatus (ProcessName, LastProcessedId, LastUpdated)
    VALUES ('MainBackfill', 0, GETDATE());
END

-- The logic to run in chunks (Simplified for demonstration, but batch-ready)
-- Use a loop or run this multiple times with different StartId/EndId
DECLARE @BatchSize INT = 1000;
DECLARE @CurrentId INT;
DECLARE @LastId INT;

SELECT @LastId = LastProcessedId FROM BackfillStatus WHERE ProcessName = 'MainBackfill';

WHILE (1=1)
BEGIN
    -- Fetch batch of records that haven't been processed
    -- We select only those where Id > LastProcessedId
    -- We insert into NotificationTracking and Outbox
    
    INSERT INTO NotificationTracking (CrmActivityId, Status, LastProcessedAt)
    SELECT Id, 'Pending', GETDATE()
    FROM crmActivity
    WHERE Id > @LastId AND Id <= (@LastId + @BatchSize)
    AND Id NOT IN (SELECT CrmActivityId FROM NotificationTracking);

    -- Insert into Outbox for those same records if they need notification
    -- This allows the outbox worker to pick them up in the next cycle
    INSERT INTO Outbox (CrmActivityId, MessageType, Payload, CreatedAt, IsProcessed, RetryCount)
    SELECT Id, 'HistoricalBackfill', 'Backfill of activity ' + CAST(Id AS NVARCHAR(10)), GETDATE(), 0, 0
    FROM crmActivity
    WHERE Id > @LastId AND Id <= (@LastId + @BatchSize)
    AND Id NOT IN (SELECT CrmActivityId FROM NotificationTracking);

    -- Update Progress
    SELECT @CurrentId = MAX(Id) FROM crmActivity WHERE Id > @LastId AND Id <= (@LastId + @BatchSize);
    
    IF @CurrentId IS NULL OR @CurrentId <= @LastId
    BEGIN
        BREAK;
    END

    UPDATE BackfillStatus 
    SET LastProcessedId = @CurrentId, 
        LastUpdated = GETDATE() 
    WHERE ProcessName = 'MainBackfill';

    SET @LastId = @CurrentId;
    
    -- Optional: WAITFOR DELAY '00:00:01'; -- Prevent resource exhaustion during heavy backfill
END
