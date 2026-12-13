# Architecture Document

## 1. Responsibilities
### CRM (Core System)
- **Owner of Truth**: Owns primary activity data, tenant settings, and business rules.
- **Idempotency Engine**: Responsible for identifying and rejecting duplicate requests based on `RequestKey`.
- **Outbox Entry**: Collects the intent to notify/webhook via the transactional Outbox.

### Infrastructure / Notification Layer
- **Independent Delivery**: Decoupled from the CRM's request-response cycle.
- **Retry Logic**: Handles network failures and broker unavailability.
- **Status Tracking**: Maintains the progress of outbound messages independent of the activity record.

## 2. Service Communication
- **Decision**: **Asynchronous** via Transactional Outbox.
- **Reliability**: When either the message broker or the destination service is unavailable:
    - The message remains in the `Outbox` table.
    - The Background Worker implements an exponential backoff strategy to retry delivery.
    - This prevents CRM performance degradation or transaction failure due to external dependencies.

## 3. Deployment Order & Migration Strategy
To maintain data consistency and ensure a smooth transition, the following sequence is mandated:

1.  **Schema Migration**: Execute the SQL migration first. This prepares `Outbox` and `NotificationTracking` tables for both new and incoming data.
2.  **Code Deployment**: Deploy the new CRM code. From this point forward, every new registration will be processed with transactional integrity, and outbox entries will be created automatically for new records.
3.  **Historical Backfill**: Run the backfill script. Because the live code is now handling all *new* data correctly, the backfill can safely populate the status and tracking tables for historical records without conflicting with the live production flow.

## 4. Error Recovery & Metrics
- **Recovery Mechanisms**:
    - **Exponential Backoff**: Retries for outbound messages.
    - **Dead Letter Queue (DLQ)**: Messages that fail after $X$ retries are moved to a DLQ for manual intervention.
- **Metrics**:
    - `Outbox_Size`: Current depth of the outbox queue.
    - `Processing_Latency`: Time from `Outbox` creation to successful delivery.
    - `Error_Rate`: Percentage of outbound messages reaching the DLQ.
    - `Backfill_Progress`: Percentage of historical data successfully migrated.
