# CRM Activity & Notification System

This project implements a robust, idempotent activity registration system with a transactional outbox for reliable notifications and webhooks.

## Overview

The system ensures that registering an activity, updating the contact's last activity timestamp, and queuing a notification occur as a single atomic operation. It prevents duplicate registrations using local idempotency and manages outbound communication asynchronously to protect the performance of the core CRM.

## Architecture Highlights

- **Idempotency**: Guaranteed via a Unique Constraint on `(TenantId, RequestKey)`.
- **Transaction Integrity**: Unified transaction boundary for data consistency.
- **Reliability**: At-least-once delivery via a Background Outbox Processor.
- **Concurrency Safeguard**: Implements a "Lease" mechanism (Status and LockedUntil) to prevent multiple worker instances from processing the same message.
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

---

# سیستم ثبت فعالیت و اعلان‌های CRM

این پروژه یک سیستم ثبت فعالیت مستحکم و Idempotent (بدون تکرار) را با استفاده از الگوی Transactional Outbox برای ارسال قابل‌توانی اعلان‌ها و وب‌هوک‌ها پیاده‌سازی می‌کند.

## نمای کلی

سیستم تضمین می‌کند که ثبت یک فعالیت، به‌روزرسانی زمان آخرین فعالیت مخاطب و قرار دادن اعلان در صف، همگی به عنوان یک عملیات اتمیک (Atomic) انجام شوند. این سیستم با استفاده از Idempotency محلی از ثبت تکراری جلوگیری کرده و از مدیریت ارتباطات خروجی به صورت ناهمگام (Asynchronous) برای محافظت از کارایی سیستم اصلی CRM استفاده می‌کند.

## ویژگی‌های معماری

- **Idempotency**: تضمین شده از طریق Unique Constraint در `(TenantId, RequestKey)`.
- **یکپارچگی تراکنشی**: مرز تراکنشی واحد برای ثبات داده‌ها.
- **قابلیت اطمینان**: تحویل حداقل یک‌بار (At-least-once) از طریق پردازش‌گر Outbox در پس‌زمینه.
- **محافظت از همزمانی**: اجرای مکانیزم "Lease" (وضعیت و LockedUntil) برای جلوگیری از پردازش همزمان یک پیام توسط چندین نمونه Worker.
- **مقیاس‌پذیری**: مهاجرت (Migration) و پر کردن داده‌ها (Backfill) مبتنی بر دسته‌بندی (Batching) برای میلیون‌ها رکورد.

## پیش‌فرض‌ها و مرزهای محدوده

برای حفظ راهکاری حداقلی و قابل دفاع، پیش‌فرض‌های زیر در نظر گرفته شده است:

- **مستقل از Broker**: پردازش‌گر `OutboxProcessor` به گونه‌ای طراحی شده است که به راحتی با هر Broker پیام‌رسانی (مانند RabbitMQ، Kafka و غیره) ادغام شود. منطق اصلی بر روی الگوی Outbox تمرکز دارد.
- **نگاشت مخاطبین**: سیستم فرض می‌کند که در هنگام ثبت، رکورد `Contact` برای هر `TenantId` وجود دارد.
- **داده‌های تاریخی**: منطق Backfill فرض می‌کند که رکوردهای تاریخی در `crmActivity` منبع اصلی برای پر کردن جداول `NotificationTracking` و `Outbox` هستند.
- **سیاست تلاش مجدد**: یک استراتژی Backoff نمایی استاندارد برای `OutboxProcessor` فرض شده است.
- **نیازمندی‌های غیرعملیاتی**: این پیاده‌سازی شامل موارد پیشرفته‌ای مانند Circuit Breakers، الگوریتم‌های AIMD یا استقرارهای Canary پیچیده نمی‌شود تا از "حداقلی بودن و قابل دفاع بودن" راهکار حفظ شود.

## شروع کار

### پیش‌نیازها

- .NET 8 SDK
- SQL Server

### پیکربندی

1. فایل `.env.example` را به `.env` کپی کرده و `DB_CONNECTION_STRING` را بروزرسانی کنید.
2. اپلیکیشن به‌طور خودکار از فایل `.env` مقادیر امنیتی را بارگذاری می‌کند.

### اجرای پروژه

1. **مهاجرت (Migration)**: اسکریپت SQL موجود در `scripts/migrate.sql` را در پایگاه داده خود اجرا کنید.
2. **API**: دستور `dotnet run --project src/CRM.Api` را اجرا کنید.
3. **Worker**: دستور `dotnet run --project src/CRM.Worker` را در یک ترمینال جداگانه اجرا کنید.

### پر کردن داده‌ها (Backfill)

اسکریپت Backfill را می‌توان به صورت دستی با استفاده از موارد زیر اجرا کرد:

- `scripts/backfill.sql` (به صورت تکرار‌شونده یا از طریق یک Job زمان‌بندی شده).

## مستندات

- **معماری**: برای تصمیمات طراحی دقیق و ترتیب استقرار، به فایل `ARCHITECTURE.md` مراجعه کنید.
- **برنامه‌ریزی**: برای نقشه‌راه اجرا و وضعیت پروژه، به فایل `PLAN.md` مراجعه کنید.
