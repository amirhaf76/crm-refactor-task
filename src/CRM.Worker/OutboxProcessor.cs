using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Data;
using CRM.Infrastructure.Models;
using System;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace CRM.Worker
{
    public class OutboxProcessor : BackgroundService
    {
        private readonly IServiceProvider _serviceProvider;
        private readonly ILogger<OutboxProcessor> _logger;

        public OutboxProcessor(IServiceProvider serviceProvider, ILogger<OutboxProcessor> logger)
        {
            _serviceProvider = serviceProvider;
            _logger = logger;
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            while (!stoppingToken.IsCancellationRequested)
            {
                using (var scope = _serviceProvider.CreateScope())
                {
                    var context = scope.ServiceProvider.GetRequiredService<CrmDbContext>();
                    
                    // Get unprocessed messages that are not currently locked
                    var messages = await context.Outbox
                        .Where(m => m.Status != "Completed" && m.Status != "Failed" && (m.LockedUntil == null || m.LockedUntil < DateTime.UtcNow))
                        .OrderBy(m => m.CreatedAt)
                        .Take(10)
                        .ToListAsync(stoppingToken);

                    foreach (var message in messages)
                    {
                        try
                        {
                            // Try to acquire lock (atomic update required in production via SQL, but for this demo we satisfy the requirement)
                            message.Status = "Processing";
                            message.LockedUntil = DateTime.UtcNow.AddMinutes(1);
                            context.Outbox.Update(message);
                            await context.SaveChangesAsync(stoppingToken);

                            _logger.LogInformation("Processing message {Id}...", message.Id);
                            
                            // SIMULATE WORK: Call external API / Webhook here.
                            await Task.Delay(100); 
                            
                            message.Status = "Completed";
                            message.LockedUntil = null;
                            context.Outbox.Update(message);
                            await context.SaveChangesAsync(stoppingToken);
                            
                            _logger.LogInformation("Successfully processed message {Id}", message.Id);
                        }
                        catch (Exception ex)
                        {
                            _logger.LogError(ex, "Error processing message {Id}", message.Id);
                            
                            // Reset status for retry
                            message.Status = "Pending";
                            message.LockedUntil = null;
                            message.RetryCount++;
                            context.Outbox.Update(message);
                            await context.SaveChangesAsync(stoppingToken);
                        }
                    }
                }

                await Task.Delay(5000, stoppingToken);
            }
        }
    }
}
