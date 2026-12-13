# Project Plan: Activity Registration and Notifications

## Project Overview
Implement an ASP.NET Core system for registering CRM activities with transactional integrity, idempotency, and reliable asynchronous notifications/webhooks.

## Requirements Summary
- Register `crmActivity` + Update `cntContact.LastActivityAt` + Insert `Outbox` in one transaction.
- **Idempotency**: Based on `RequestKey` at the Tenant level.
- **Decoupling**: API must not send webhooks directly; use an Outbox pattern.
- **Communication**: At-least-once delivery for Notifications/Webhooks.
- **Independent Status**: Decouple notification status from the `crmActivity` table.
- **Migration/Backfill**: Re-runnable migration and backfill for millions (concurrent/historical).
- **Testing**: Automated tests for concurrency, duplicate processing, and backfill.

## Phased Implementation

### Phase 1: Core Infrastructure & Transactional Integrity (Mandatory)
- **Schema**: `crmActivity`, `Outbox`, `NotificationTracking`.
- **Transactional RegisterActivity**: `Insert crmActivity` + `Update cntContact.LastActivityAt` + `Insert Outbox`.
- **Idempotency**: Unique constraint on `(TenantId, RequestKey)`.
- **Decoupling**: API writes to `Outbox` only.

### Phase 2: Asynchronous Communication (Mandatory)
- **Outbox Processor**: Background worker polling `Outbox`.
- **Retries**: Handles failures in the broker/destination.
- **Consumer Idempotency**: Use `NotificationTracking` to ensure "exactly-once" processing.

### Phase 3: Migration & Backfill (Mandatory)
- **Migration**: Idempotent SQL script.
- **Backfill Strategy**:
    - Primary goal: Populate `NotificationTracking` and `Outbox` for historical records.
    - Batching: Chunked processing (1,000 records) ordered by PK.
    - Concurrency: `SKIP LOCKED` or a "Claim" mechanism.

### Phase 4: Testing & Documentation (Mandatory)
- **Concurrency Test**: Multiple registrations of same `RequestKey`.
- **Backfill Test**: Crash/Retry simulation on the backfill script.
- **Documentation**: `ARCHITECTURE.md` and `README.md`.

## Progress Tracking
- [x] File Structure & Planning Initiated
- [ ] Phase 1 Implementation
- [ ] Phase 2 Implementation
- [ ] Phase 3 Implementation
- [ ] Phase 4 Implementation
