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

### Phase 1: Core Infrastructure & Transactional Integrity (Completed)
- **Schema**: `crmActivity`, `Outbox`, `NotificationTracking`.
- **Transactional RegisterActivity**: `Insert crmActivity` + `Update cntContact.LastActivityAt` + `Insert Outbox`.
- **Idempotency**: Unique constraint on `(TenantId, RequestKey)`.
- **Decoupling**: API writes to `Outbox` only.

### Phase 2: Asynchronous Communication (Completed)
- **Outbox Processor**: Background worker polling `Outbox`.
- **Retries**: Handles failures in the broker/destination.
- **Consumer Idempotency**: Use `NotificationTracking` to ensure "exactly-once" processing.
- **Concurrency Safety**: Implementation of "Lease" mechanism (Status/LockedUntil) to prevent multi-worker collisions.

### Phase 3: Migration & Backfill (Completed)
- **Migration**: Idempotent SQL script provided.
- **Backfill Strategy**:
    - Primary goal: Populate `NotificationTracking` and `Outbox` for historical records.
    - Batching: Chunked processing (1,000 records) ordered by PK.
    - Concurrency: State-tracking to support resume-able batches.

### Phase 4: Testing & Documentation (Completed)
- **Concurrency Test**: Multiple registrations of same `RequestKey`.
- **Backfill Test**: Functional test verifying state progression.
- **Documentation**: `ARCHITECTURE.md` and `README.md` complete.

## Progress Tracking
- [x] File Structure & Planning Initiated
- [x] Phase 1 Implementation
- [x] Phase 2 Implementation
- [x] Phase 3 Implementation
- [x] Phase 4 Implementation