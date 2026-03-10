using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using MyAspCore.DTOs;

namespace MyAspCore.Controllers;

[ApiController]
[Route("api/[controller]")]
public class HealthController : ControllerBase
{
    private readonly IConfiguration _configuration;

    public HealthController(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    [HttpGet("ping-sql")]
    public async Task<ActionResult<ApiResponse<object>>> PingSql(CancellationToken cancellationToken)
    {
        var connectionString = _configuration.GetConnectionString("DefaultConnection");

        if (string.IsNullOrWhiteSpace(connectionString))
        {
            return StatusCode(500, ApiResponse<object>.FailureResponse("Missing SQL connection string"));
        }

        try
        {
            await using var connection = new SqlConnection(connectionString);
            await connection.OpenAsync(cancellationToken);

            await using var command = new SqlCommand("SELECT 1", connection);
            var result = await command.ExecuteScalarAsync(cancellationToken);

            return Ok(ApiResponse<object>.SuccessResponse(new
            {
                database = connection.Database,
                dataSource = connection.DataSource,
                serverVersion = connection.ServerVersion,
                ping = result
            }, "SQL connection successful"));
        }
        catch (Exception ex)
        {
            return StatusCode(500, ApiResponse<object>.FailureResponse("SQL connection failed", new List<string> { ex.Message }));
        }
    }
}
