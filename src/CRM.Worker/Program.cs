using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Data;

var builder = Host.CreateApplicationBuilder(args);

// Configure DB (In a real app, this would use a .env/appsettings.json)
builder.Services.AddDbContext<CrmDbContext>(options =>
    options.UseSqlServer("Server=.;Database=CRM;User Id=sa;Password=YourStrongPassword123;TrustServerCertificate=True;"));

builder.Services.AddHostedService<CRM.Worker.OutboxProcessor>();

var host = builder.Build();
host.Run();
