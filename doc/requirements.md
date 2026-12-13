# Project Requirements: CRM Activity Refactoring

## Business Requirements

- **Activity Registration**: Support the registration of customer activities and the automatic update of the contact's last activity timestamp.
- **Idempotency**: Ensure that duplicate registration requests with the same `RequestKey` within a specific Tenant do not result in duplicate activities.
- **Reliability**: The system must ensure that service disconnections or message redeliveries do not lead to lost events or the creation of duplicate notifications.
- **Data Integrity**: Maintain data consistency throughout the phased migration from the old system to the new architecture.

## Technical Requirements

- **Technology Stack**
  - Framework: ASP.NET Core
  - Database: SQL Server
- **Transactional Integrity**: Activity registration and `LastActivityAt` updates must be performed within a defined transaction boundary.
- **Decoupling**: Remove direct API dependencies on Webhook delivery. Implement a producer-consumer event architecture (technology choice is open).
- **Database Schema Optimization**
  - Decouple notification and Webhook processing statuses from the `crmActivity` table.
  - Provide re-runnable Migration and Backfill scripts.
- **High-Volume Processing**:
  - The backfill process must be capable of handling millions of records while simultaneously supporting live data writes.
- **Quality Assurance**: Implement at least two automated tests covering:
  - Concurrent registration scenarios.
  - Duplicate message processing.
  - Backfill re-execution logic.

## Architectural Requirements

- **Responsibility Mapping**: Define and justify which responsibilities remain within the CRM and which are decoupled into independent services.
- **Communication Strategy**: Define the communication model (Synchronous vs. Asynchronous) and the failure handling strategy for disconnected services or brokers.
- **Migration Strategy**: Define the deployment, migration, and backfill order for parallel operation of old and new systems to ensure data compatibility.
- **Observability & Recovery**: Define mechanisms and metrics for error recovery and migration validation.
- **Documentation**: All architectural decisions, constraints, and logic must be documented in a dedicated `ARCHITECTURE.md` file.
