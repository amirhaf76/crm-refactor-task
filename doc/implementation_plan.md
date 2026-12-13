# Implementation Plan: CRM Activity Refactoring

**Phase 1: Infrastructure & Backend Foundation**
- [ ] **Schema Migration**:
    - Create the new `crmActivity` table.
    - Create the `Outbox` table (to support eventual consistency for dual-write).
    - Create the `DeadLetterQueue` (DLQ) table for persistent sync failures.
- [ ] **Outbox Relay Service**:
    - Develop a background service to poll the `Outbox` table.
    - Implement exponential backoff retry logic for legacy system updates.
    - Implement logic to move failed messages to the DLQ.
- [ ] **Observability**:
    - Build a "light dashboard" to monitor Outbox processing rates, success/fail counts, and DLQ size.
- [ ] **Validation Suite**:
    - Create automated tests for concurrency, duplicate message handling (idempotency), and backfill logic.

**Phase 2: Integration & Migration**
- [ ] **Dual-write Logic**:
    - Modify the primary activity registration flow to perform a local transaction: write to new `crmActivity` + insert into `Outbox`.
    - Ensure the relay handles the update to the legacy database.
- [ ] **High-Water-Mark Backfill**:
    - Develop the backfill script to migrate millions of records.
    - Ensure no-lock behavior by processing IDs in sequential order.
- [ ] **Canary Deployment**:
    - Deploy the new system to 10% of users/tenants.
- [ ] **Migration Validation**:
    - Compare data parity between old and new systems during the canary phase.
