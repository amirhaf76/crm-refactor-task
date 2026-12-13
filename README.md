# CRM Activity & Notification System

This project implements a robust, idempotent activity registration system with a transactional outbox for reliable notifications and webhooks.

## Overview

The system ensures that registering an activity, updating the contact's last activity timestamp, and queuing a notification occur as a single atomic operation. It prevents duplicate registrations using local idempotency and manages outbound communication asynchronously to protect the performance of the core CRM.

## Architecture Highlights

- **Idempotency**: Guaranteed via a Unique Constraint on `(TenantId, RequestKey)`.
- **Transaction Integrity**: Unified transaction boundary for data consistency.
- **Reliability**: At-least-once delivery via a Background Outbox Processor.
- **Scalability**: Batch-based migration and backfill for millions of records.

## Assumptions & Scope Boundaries

To keep the solution minimal and defensible, the following assumptions were made:

- **Broker Agnostic**: The `OutboxProcessor` is designed to be easily integrated with any message broker (RabbitMQ, Kafka, etc.). The core logic focuses on the *Outbox* pattern rather than a specific transport protocol.
- **Contact Mapping**: The system assumes that a `Contact` record exists for every `TenantId` during the registration flow.
- **Historical Data**: The backfill logic assumes that historical records in `crmActivity` are the primary source for populating the `NotificationTracking` and `Outbox` tables.
- **Retry Policy**: A standard exponential backoff strategy is assumed for the `OutboxProcessor`.
- **Non-Functional Requirements**: This implementation does not include advanced circuit breakers, AIMD algorithms, or complex canary deployments to maintain the "minimal and defensible" requirement.

## Getting Started

### Prerequisites

- .NET 8 SDK
- SQL Server

### Configuration

1. Copy `.env.example` to `.env` and update the `DB_CONNECTION_STRING`.
2. The application will automatically load secrets from the `.env` file.

### Running the Project

1. **Migration**: Run the SQL script in `scripts/migrate.sql` against your database.
2. **API**: Run `dotnet run --project src/CRM.Api`.
3. **Worker**: Run `dotnet run --project src/CRM.Worker` in a separate terminal.

### Backfill

The backfill script can be executed manually using:

- `scripts/backfill.sql` (Run iteratively or via a scheduled job).

## Documentation

- **Architecture**: See `ARCHITECTURE.md` for detailed design decisions and deployment order.
- **Planning**: See `PLAN.md` for the implementation roadmap and status.
