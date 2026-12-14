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
- **Concurrency Safeguard**: Uses a "Lease" mechanism (Status and LockedUntil) to prevent multiple worker instances from processing the same message.

## 2. Service Communication

- **Decision**: **Asynchronous** via Transactional Outbox.
- **Reliability**: When either the message broker or the destination service is unavailable:
  - The message remains in the `Outbox` table.
  - The Background Worker implements an exponential backoff strategy to retry delivery.
  - This prevents CRM performance degradation or transaction failure due to external dependencies.

## 3. Deployment Order & Migration Strategy

To maintain data consistency and ensure a smooth transition, the following sequence is mandated:

1. **Schema Migration**: Execute the SQL migration first. This prepares `Outbox` and `NotificationTracking` tables for both new and incoming data.
2. **Code Deployment**: Deploy the new CRM code. From this point forward, every new registration will be processed with transactional integrity, and outbox entries will be created automatically for new records.
3. **Historical Backfill**: Run the backfill script. Because the live code is now handling all *new* data correctly, the backfill can safely populate the status and tracking tables for historical records without conflicting with the live production flow.

## 4. Error Recovery & Metrics

- **Recovery Mechanisms**:
  - **Exponential Backoff**: Retries for outbound messages.
  - **Dead Letter Queue (DLQ)**: Messages that fail after $X$ retries are moved to a DLQ for manual intervention.
- **Metrics**:
  - `Outbox_Size`: Current depth of the outbox queue.
  - `Processing_Latency`: Time from `Outbox` creation to successful delivery.
  - `Error_Rate`: Percentage of outbound messages reaching the DLQ.
  - `Backfill_Progress`: Percentage of historical data successfully migrated.

## ۵. خلاصه‌ی معماری (Persian Summary)

**چه مسئولیت هایی را در CRMنگه می دارید و چه بخش هایی را مستقل می کنید؟ چرا؟**
مسئولیت‌های CRM شامل حفظ منطق تجاری اصلی (ثبت فعالیت + به‌روزرسانی مخاطب) و یکپارگی تراکنشی (Transactional Integrity) در یک واحد است. ارسال نوتیفیکیشن‌ها و وب‌هوک‌ها از چرخه اصلی API جدا شده‌اند. علت این جداسازی، تضمین کارایی و پایداری سیستم CRM در برابر تأخیر یا قطعی سرویس‌های خارجی است تا عملیات اصلی با شکست مواجه نشود.

**ارتباط سرویس ها را Syncیا Asyncطراحی می کنید؟ در صورت قطع سرویس مقصد یا Brokerچه اتفاقی می افتد؟**
ارتباط برای اثرات جانبی (Side Effects) به صورت ناهم‌زمان (Async) با استفاده از الگوی Transactional Outbox طراحی شده است. در صورت قطع سرویس مقصد یا Broker، پیام‌ها در جدول Outbox ذخیره شده و توسط Worker با مکانیزم Retry (با تقلب بازگشتِ نمایی یا Exponential Backoff) تا زمان رفع قطعی یا زمان تعیین شده مجدداً ارسال می‌شوند. این کار باعث جلوگیری از از دست رفتن پیام‌ها و حفظ سرعت سیستم می‌شود.

**اگر نسخه قدیم و جدید همزمان اجرا شوند ،ترتیب Deploy، Migrationو Backfillچگونه است تا داده ها ناسوگار نشوند؟**
برای جلوگیری از ناسازگاری داده‌ها، ترتیب اجرا به این صورت است:
۱. مهاجرت دیتابیس (Schema Migration): تهیه جداول یا ستون‌های جدید بدون حذف ساختارهای قدیمی.
۲. استقرار کد جدید (Code Deployment): استقرار کدی که با هر دو ساختار (قدیمی و جدید) سازگار است.
۳. اجرای Backfill: پر کردن داده‌های قدیمی در ساختار جدید.
با این ترتیب، داده‌های جدید توسط کد صحیح پردازش می‌شوند و داده‌های قدیمی به آرامی منتقل می‌شوند.

**برای بازیابی خطاها و بررسی صحت مهاجرت چه مکانیزم و شاخص هایی در نظر می گیرید؟**
برای بازیابی خطاها از مکانیزم State Tracking در جدول BackfillStatus (برای ادامه اجرای ناقص) و RetryCount در جدول Outbox (برای ارسال مجدد پیام‌ها) استفاده می‌شود. شاخص‌های کلیدی شامل نرخ موفقیت ارسال، تأخیر پردازش Outbox (Lag)، و درصد پیشرفت Backfill هستند.
