using MyAspCore.DTOs;

namespace MyAspCore.Services
{
    public interface IAuthService
    {
        UserDto Register(RegisterRequest request);
        (string Token, UserDto User) Login(LoginRequest request);
        UserDto? GetUser(int id);
    }
}
