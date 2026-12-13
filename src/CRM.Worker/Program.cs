using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Data;
using DotNetEnv;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

// Load .env file
Env.Load();

var builder = Host.CreateApplicationBuilder(args);

// Ensure the configuration pulls from environment variables
builder.Configuration.AddEnvironmentVariables();

builder.Services.AddDbContext<CrmDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddHostedService<CRM.Worker.OutboxProcessor>();

var host = builder.Build();
host.Run();
