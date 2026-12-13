# Requirements Resolution Log - CRM Migration

This document tracks the architectural decisions made during the "grill-me" session to ensure a senior-level understanding of the migration.

## Topic 1: Transaction Boundary
- **Decision:** All three core operations must reside in a single database transaction:
    1. Insert into `crmActivity`
    2. Update `Contact.LastActivityAt`
    3. Insert into `Outbox`
- **Isolation Level:** `Read Committed` to maintain high throughput.
- **Concurrency Strategy:** Use row-level locking/atomic updates to prevent "lost updates" on the `Contact` record without the performance penalties of `Serializable` isolation.
- **Failure Handling:** Any failure in any of the three steps results in a full rollback, ensuring no partial registrations occur.

## Topic 2: Status Separation
- **Decision:** Decouple status tracking into specialized log tables (`ActivityNotificationLog`, `ActivityWebhookLog`).
- **Legacy Compatibility:** The existing `WebhookSent` and `NotificationCreated` columns in the legacy database will remain.
- **Sync Strategy:** The Outbox Relay will perform "back-feeding" to update these legacy columns, maintaining backward compatibility for legacy UI and reports until decommission.
- **Source of Truth:** The new log tables are the primary source of truth for all new system logic.

## Topic 3: Dual-Write vs. Isolation
- **Consistency Gap (In-Flight Problem):**
    - **Decision:** Adopt **UI Masking (Option A)** as the primary strategy. The New API will return the `RequestKey` (UUID v7), allowing the frontend to state-manage the "Pending" status.
    - **Alternative Documented:** **High-Water-Mark Read (Option B)** will be documented in the project's core architecture files as a secondary strategy if UI-level masking is insufficient for specific legacy workflows.
- **Idempotency & Ordering:**
    - **Decision:** Combine **Version-Based Conditional Updates** with **Deterministic Updates**.
    - **Mechanism:** Every outbox entry includes a monotonic `Version` (or timestamp-ordered sequence). The Relay performs a conditional update: `UPDATE LegacyTable SET ... WHERE ID = @Id AND Version < @EventVersion`.
- **Poison Pills & Failure Handling:**
    - **Decision:** Implement a **Dead Letter Queue (DLQ)** strategy.
    - **Strategy:** 
        1. **Error Classification:** Distinguish between transient (network/locks) and permanent (schema/logic) errors.
        2. **Bounded Retries:** Use exponential backoff for transient errors.
        3. **DeadLetterOutbox:** Move failed items to a specialized table with error metadata after max retries to unblock the pipeline.
        4. **Circuit Breaker:** Stop the relay if the failure rate hits a systemic threshold.

## Topic 4: Migration Order & Safety
- **Decision:** Adopt **Option 2: Account/Tenant Canary**.
- **Rationale:** Since the system lacks cross-tenant interactions, splitting by Tenant/Account ensures a consistent source of truth for each customer and minimizes "Split-Brain" risk.
- **Safety Constraints:**
    1. **Cross-Talk Audit:** Confirm zero shared global states/tables accessible across the New/Legacy boundary.
    2. **Weighted Sampling:** The 10% canary must be weighted by data volume/activity, not just count.
    3. **Referential Integrity:** Shared master data (e.g., Global Product Catalogs) must be accessible by both systems.
