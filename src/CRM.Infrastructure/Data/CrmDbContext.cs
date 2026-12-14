using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Models;

namespace CRM.Infrastructure.Data
{
    public class CrmDbContext : DbContext
    {
        public CrmDbContext(DbContextOptions<CrmDbContext> options) : base(options) { }

        public DbSet<CrmActivity> Activities { get; set; }
        public DbSet<Outbox> Outbox { get; set; }
        public DbSet<NotificationTracking> NotificationTracking { get; set; }
        public DbSet<Contact> Contacts { get; set; }
        public DbSet<BackfillStatus> BackfillStatus { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            // Idempotency: Unique constraint on TenantId and RequestKey
            modelBuilder.Entity<CrmActivity>()
                .HasIndex(a => new { a.TenantId, a.RequestKey })
                .IsUnique();

            base.OnModelCreating(modelBuilder);
        }
    }
}
