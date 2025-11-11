using BCrypt.Net;

namespace SeriesAppApi.Services
{
    public static class PasswordHasher
    {
        public static string HashPassword(string plain)
        {
            return BCrypt.Net.BCrypt.HashPassword(plain);
        }

        public static bool VerifyPassword(string plain, string hash)
        {
            return BCrypt.Net.BCrypt.Verify(plain, hash);
        }
    }
}