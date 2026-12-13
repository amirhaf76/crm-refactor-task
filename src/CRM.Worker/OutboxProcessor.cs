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
                    
                    // Get unprocessed messages. SKIP LOCKED is a great way to handle concurrency if supported by DB, 
                    // but for minimal simplicity, we'll use the standard Fetch + Update logic.
                    var messages = await context.Outbox
                        .Where(m => !m.IsProcessed)
                        .OrderBy(m => m.CreatedAt)
                        .Take(10)
                        .ToListAsync(stoppingToken);

                    foreach (var message in messages)
                    {
                        try
                        {
                            _logger.LogInformation("Processing message {Id}...", message.Id);
                            
                            // SIMULATE WORK: Call external API / Webhook here.
                            // Because we are in the Worker, it would stay here if the external service was slow.
                            await Task.Delay(100); 

                            message.IsProcessed = true;
                            context.Outbox.Update(message);
                            await context.SaveChangesAsync(stoppingToken);
                            
                            _logger.LogInformation("Successfully processed message {Id}", message.Id);
                        }
                        catch (Exception ex)
                        {
                            _logger.LogError(ex, "Error processing message {Id}", message.Id);
                            // Message remains IsProcessed = false for next retry
                        }
                    }
                }

                await Task.Delay(5000, stoppingToken);
            }
        }
    }
}
