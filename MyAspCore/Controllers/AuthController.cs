using Microsoft.AspNetCore.Mvc;
using MyAspCore.DTOs;

namespace MyAspCore.Controllers
{
    [ApiController]
    [Route("api/auth")]
    public class AuthController : ControllerBase
    {
        // Mock "database"
        private static readonly List<(int Id, string Email, string Password, string FullName)> Users = new()
        {
            (1, "demo@gmail.com", "123456", "Demo User")
        };

        [HttpPost("register")]
        public ActionResult<ApiResponse<UserDto>> Register([FromBody] RegisterRequest request)
        {
            if (request == null)
                return BadRequest(ApiResponse<UserDto>.FailureResponse("Invalid payload"));

            if (string.IsNullOrWhiteSpace(request.Email) || string.IsNullOrWhiteSpace(request.Password))
                return BadRequest(ApiResponse<UserDto>.FailureResponse("Email and Password are required"));

            var existed = Users.Any(u => u.Email.Equals(request.Email, StringComparison.OrdinalIgnoreCase));
            if (existed)
                return Conflict(ApiResponse<UserDto>.FailureResponse("Email already exists"));

            var newId = Users.Count == 0 ? 1 : Users.Max(x => x.Id) + 1;
            Users.Add((newId, request.Email.Trim(), request.Password, request.FullName ?? string.Empty));

            var user = new UserDto
            {
                Id = newId,
                Email = request.Email.Trim(),
                FullName = request.FullName ?? string.Empty
            };

            return Ok(ApiResponse<UserDto>.SuccessResponse(user, "Register success"));
        }

        [HttpPost("login")]
        public ActionResult<ApiResponse<object>> Login([FromBody] LoginRequest request)
        {
            if (request == null)
                return BadRequest(ApiResponse<object>.FailureResponse("Invalid payload"));

            if (string.IsNullOrWhiteSpace(request.Email) || string.IsNullOrWhiteSpace(request.Password))
                return BadRequest(ApiResponse<object>.FailureResponse("Email and Password are required"));

            var user = Users.FirstOrDefault(u => u.Email.Equals(request.Email, StringComparison.OrdinalIgnoreCase));
            if (user == default)
                return Unauthorized(ApiResponse<object>.FailureResponse("Invalid email or password"));

            if (user.Password != request.Password)
                return Unauthorized(ApiResponse<object>.FailureResponse("Invalid email or password"));

            // mock token
            var result = new
            {
                token = $"mock-token-{user.Id}-{Guid.NewGuid():N}",
                user = new UserDto
                {
                    Id = user.Id,
                    Email = user.Email,
                    FullName = user.FullName
                }
            };

            return Ok(ApiResponse<object>.SuccessResponse(result, "Login success"));
        }

        // mock api get user by id
        [HttpGet("users/{id:int}")]
        public ActionResult<ApiResponse<UserDto>> GetUser(int id)
        {
            var user = Users.FirstOrDefault(u => u.Id == id);
            if (user == default)
                return NotFound(ApiResponse<UserDto>.FailureResponse("User not found"));

            var dto = new UserDto
            {
                Id = user.Id,
                Email = user.Email,
                FullName = user.FullName
            };

            return Ok(ApiResponse<UserDto>.SuccessResponse(dto));
        }
    }
}
