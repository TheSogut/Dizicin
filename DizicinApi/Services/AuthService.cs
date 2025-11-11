using Microsoft.EntityFrameworkCore;
using BCrypt.Net;
using SeriesAppApi.Data;

namespace DizicinApi.Services
{
    public class AuthService : IAuthService
    {
        private readonly AppDbContext _context;

        public AuthService(AppDbContext context)
        {
            _context = context;
        }

        public async Task<LoginResponseDto?> LoginAsync(LoginRequestDto request)
        {
            var user = await _context.User
                .FirstOrDefaultAsync(u => u.Username == request.Username);

            if (user == null)
                return null;

            // Şifre doğrulama
            bool passwordMatch = BCrypt.Net.BCrypt.Verify(request.Password, user.Password);
            if (!passwordMatch)
                return null;

            return new LoginResponseDto
            {
                Id = user.ID,
                Username = user.Username
            };
        }
    }
}