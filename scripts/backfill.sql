-- Initialize progress tracking
IF NOT EXISTS (SELECT 1 FROM BackfillStatus WHERE ProcessName = 'MainBackfill')
BEGIN
    INSERT INTO BackfillStatus (ProcessName, LastProcessedId, LastUpdated)
    VALUES ('MainBackfill', 0, GETDATE());
END

-- The logic to run in chunks
DECLARE @BatchSize INT = 1000;
DECLARE @CurrentId INT;
DECLARE @LastId INT;

SELECT @LastId = LastProcessedId FROM BackfillStatus WHERE ProcessName = 'MainBackfill';

WHILE (1=1)
BEGIN
    -- Fetch batch of records that haven't been processed and are > LastProcessedId
    -- We insert into NotificationTracking first to mark them as 'claimed' by the backfill
    
    INSERT INTO NotificationTracking (CrmActivityId, Status, LastProcessedAt)
    SELECT Id, 'Pending', GETDATE()
    FROM crmActivity
    WHERE Id > @LastId AND Id <= (@LastId + @BatchSize)
    AND Id NOT IN (SELECT CrmActivityId FROM NotificationTracking);

    -- Insert into Outbox for those same records
    INSERT INTO Outbox (CrmActivityId, MessageType, Payload, CreatedAt, Status, RetryCount)
    SELECT Id, 'HistoricalBackfill', 'Backfill of activity ' + CAST(Id AS NVARCHAR(10)), GETDATE(), 'Pending', 0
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
