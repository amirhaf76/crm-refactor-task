using Microsoft.EntityFrameworkCore;
using CRM.Infrastructure.Data;
using DotNetEnv;
using Microsoft.Extensions.Configuration;

// Load .env file
Env.Load();

var builder = WebApplication.CreateBuilder(args);

// Ensure the configuration pulls from environment variables
builder.Configuration.AddEnvironmentVariables();

builder.Services.AddDbContext<CrmDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

var app = builder.Build();

app.MapGet("/", () => "CRM API is running!");

app.Run();
