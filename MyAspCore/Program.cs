using DotNetEnv;
using MyAspCore.Extensions;
using MyAspCore.Modules.Middleware;

Env.Load();

var builder = WebApplication.CreateBuilder(args);

// Load .env into configuration
builder.Configuration.AddEnvironmentVariables();

// Register app modules/services
builder.Services.AddAppServices(builder.Configuration);
builder.Services.AddExceptionModule();

var app = builder.Build();

app.UseAppMiddlewares();

app.MapControllers();

app.Run();
