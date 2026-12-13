using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Data;
using CRM.Infrastructure.Models;
using System;
using System.Threading.Tasks;

namespace CRM.Infrastructure.Services
{
    public class ActivityService
    {
        private readonly CrmDbContext _context;

        public ActivityService(CrmDbContext context)
        {
            _context = context;
        }

        public async Task<bool> RegisterActivityAsync(string tenantId, string requestKey, string description)
        {
            // Use a transaction to ensure all parts succeed or fail together
            using var transaction = await _context.Database.BeginTransactionAsync();
            try
            {
                // 1. Insert or check for idempotency
                // The database unique constraint (TenantId, RequestKey) will catch duplicates
                var activity = new CrmActivity
                {
                    TenantId = tenantId,
                    RequestKey = requestKey,
                    Description = description,
                    CreatedAt = DateTime.UtcNow,
                    LastActivityAt = DateTime.UtcNow
                };

                _context.Activities.Add(activity);
                await _context.SaveChangesAsync();

                // 2. Update Contact's LastActivityAt
                // Assuming a contact exists or we are updating a placeholder
                // For this task, we'll assume we find a contact record associated with the tenant
                // or use a simplified logic as per "not full implementation of business services"
                // We'll look for a contact with the same TenantId.
                var contact = await _context.Contacts
                    .FirstOrDefaultAsync(c => c.TenantId == tenantId);
                
                if (contact != null)
                {
                    contact.LastActivityAt = DateTime.UtcNow;
                    _context.Contacts.Update(contact);
                    await _context.SaveChangesAsync();
                }

                // 3. Insert into Outbox
                var outboxEntry = new Outbox
                {
                    CrmActivityId = activity.Id,
                    MessageType = "ActivityRegistered",
                    Payload = $"Activity {activity.Id} registered for {requestKey}",
                    CreatedAt = DateTime.UtcNow,
                    IsProcessed = false,
                    RetryCount = 0
                };

                _context.Outbox.Add(outboxEntry);
                await _context.SaveChangesAsync();

                await transaction.CommitAsync();
                return true;
            }
            catch (DbUpdateException ex) when (ex.InnerException?.Message.Contains("unique") == true || 
                                               ex.Message.Contains("Unique constraint"))
            {
                // Idempotency check hit
                await transaction.RollbackAsync();
                // Return false to indicate a duplicate request was handled
                return false;
            }
            catch (Exception)
            {
                await transaction.RollbackAsync();
                throw;
            }
        }
    }
}
