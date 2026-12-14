using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Data;
using CRM.Infrastructure.Models;
using System;
using System.Threading.Tasks;
using System.Linq;

namespace CRM.Infrastructure.Services
{
    public class ActivityService
    {
        private readonly CrmDbContext _context;

        public ActivityService(CrmDbContext context)
        {
            _context = context;
        }

        public async Task<bool> RegisterActivityAsync(string tenantId, int contactId, string requestKey, string title)
        {
            using var transaction = await _context.Database.BeginTransactionAsync();
            try
            {
                var activity = new CrmActivity
                {
                    TenantId = tenantId,
                    ContactId = contactId,
                    RequestKey = requestKey,
                    Title = title,
                    CreatedAt = DateTime.UtcNow,
                    LastActivityAt = DateTime.UtcNow
                };
    
                _context.Activities.Add(activity);
                await _context.SaveChangesAsync();
    
                var contact = await _context.Contacts
                    .FirstOrDefaultAsync(c => c.Id == contactId);
                
                if (contact != null)
                {
                    contact.LastActivityAt = DateTime.UtcNow;
                    _context.Contacts.Update(contact);
                    await _context.SaveChangesAsync();
                }
    
                var outboxEntry = new Outbox
                {
                    CrmActivityId = activity.Id,
                    MessageType = "ActivityRegistered",
                    Payload = $"Activity {activity.Id} registered for {requestKey}",
                    CreatedAt = DateTime.UtcNow,
                    Status = "Pending",
                    RetryCount = 0
                };
    
                _context.Outbox.Add(outboxEntry);
                await _context.SaveChangesAsync();
    
                await transaction.CommitAsync();
                return true;
            }
            catch (DbUpdateException ex)
            {
                await transaction.RollbackAsync();
                // Check for unique constraint violation (SQLite or SQL Server)
                if (ex.Message.Contains("UNIQUE") || ex.InnerException?.Message.Contains("UNIQUE") == true)
                {
                    return false;
                }
                throw;
            }
            catch (Exception)
            {
                await transaction.RollbackAsync();
                throw;
            }
        }
    }
}
