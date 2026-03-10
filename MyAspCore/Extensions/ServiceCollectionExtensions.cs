using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

namespace MyAspCore.Extensions;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddAppServices(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddControllers();
        services.AddEndpointsApiExplorer();
        services.AddSwaggerGen();

        services.AddCors(options =>
        {
            options.AddPolicy("DefaultCors", policy =>
            {
                policy.AllowAnyHeader()
                    .AllowAnyMethod()
                    .AllowAnyOrigin();
            });
        });

        var jwtIssuer = Environment.GetEnvironmentVariable("JWT_ISSUER") ?? "MyAspCore";
        var jwtAudience = Environment.GetEnvironmentVariable("JWT_AUDIENCE") ?? "MyAspCoreClient";
        var jwtSecret = Environment.GetEnvironmentVariable("JWT_SECRET") ?? "please_change_this_secret_key_min_32_chars";

        var sqlServerHost = Environment.GetEnvironmentVariable("SQLSERVER_HOST") ?? "localhost";
        var sqlServerPort = Environment.GetEnvironmentVariable("SQLSERVER_PORT") ?? "1433";
        var sqlServerDatabase = Environment.GetEnvironmentVariable("SQLSERVER_DATABASE") ?? "MyAspCoreDb";
        var sqlServerUser = Environment.GetEnvironmentVariable("SQLSERVER_USER") ?? "sa";
        var sqlServerPassword = Environment.GetEnvironmentVariable("SQLSERVER_PASSWORD") ?? "Your_password123";
        var sqlServerTrustServerCertificate = Environment.GetEnvironmentVariable("SQLSERVER_TRUST_SERVER_CERTIFICATE") ?? "true";

        var sqlServerConnection =
            $"Server={sqlServerHost},{sqlServerPort};Database={sqlServerDatabase};User Id={sqlServerUser};Password={sqlServerPassword};TrustServerCertificate={sqlServerTrustServerCertificate};";

        configuration["ConnectionStrings:DefaultConnection"] = sqlServerConnection;

        services
            .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
            .AddJwtBearer(options =>
            {
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidateAudience = true,
                    ValidateIssuerSigningKey = true,
                    ValidateLifetime = true,
                    ValidIssuer = jwtIssuer,
                    ValidAudience = jwtAudience,
                    IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret)),
                    ClockSkew = TimeSpan.Zero
                };
            });

        services.AddAuthorization();

        return services;
    }
}
