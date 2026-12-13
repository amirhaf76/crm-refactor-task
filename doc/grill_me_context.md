# Grill-Me Session Context

This file tracks the progress of the architecture review session.

## Current Status
- **Session Mode:** Grill-Me (Strict Senior Architect)
- **Completed Topics:**
    - Topic 1: Transaction Boundary (Finalized)
    - Topic 2: Status Separation (Finalized)
    - Topic 3: Dual-Write vs Isolation (Finalized)
    - Topic 4: Migration Order & Safety (Finalized)
- **Pending Topics:**
    - Topic 5: Idempotency & Failure Handling (Deep Dive)
    - Topic 6: Observability & Validation

## Decisions Summary (Reference)
- Standardized on UUID v7 for `RequestKey`.
- Outbox Pattern adopted for dual-write consistency.
- Local transaction includes Activity Insert, Contact Update, and Outbox Entry.
- New log tables for statuses; Legacy columns updated by Relay.
- UI Masking strategy for consistency gaps.
- Version-based conditional updates for idempotency and ordering.
- DLQ strategy for handle poison pills.
- Account/Tenant Canary for gradual rollout.

## Next Action
- Resume Topic 5: Idempotency & Failure Handling (Deep Dive)
