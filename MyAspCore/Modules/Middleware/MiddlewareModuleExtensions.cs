namespace MyAspCore.Modules.Middleware;

public static class MiddlewareModuleExtensions
{
    public static IServiceCollection AddExceptionModule(this IServiceCollection services)
    {
        // Reserved for future exception-related services
        return services;
    }

    public static WebApplication UseAppMiddlewares(this WebApplication app)
    {
        app.UseMiddleware<ExceptionMiddleware>();

        if (app.Environment.IsDevelopment())
        {
            app.UseSwagger();
            app.UseSwaggerUI();
        }
        else
        {
            app.UseHsts();
        }

        app.UseHttpsRedirection();
        app.UseCors("DefaultCors");
        app.UseAuthentication();
        app.UseAuthorization();

        return app;
    }
}
