using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;
using SeriesAppApi.Services;
using DizicinApi.Services;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    private readonly ITokenService _tokenService;
    private readonly AppDbContext _context;

    public AuthController(IAuthService authService, ITokenService tokenService, AppDbContext context)
    {
        _authService = authService;
        _tokenService = tokenService;
        _context = context;
    }

    [AllowAnonymous]
    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterRequestDto dto)
    {
        if (await _context.User.AnyAsync(u => u.Username == dto.Username))
            return Conflict("Kullanıcı adı zaten kayıtlı.");

        if (await _context.User.AnyAsync(u => u.Email == dto.Email))
            return Conflict("E-posta zaten kayıtlı.");

        var hashedPassword = PasswordHasher.HashPassword(dto.Password);

        var user = new User
        {
            FirstName = dto.FirstName,
            LastName = dto.LastName,
            Username = dto.Username,
            Email = dto.Email,
            BirthDate = dto.BirthDate,
            Password = hashedPassword,
            Gender = dto.Gender,
            ProfilePhoto = dto.ProfilePhotoBase64,
            CoverPhoto = dto.CoverPhotoBase64,
            Biography = dto.Biography,
            RegisterDate = DateTime.UtcNow
        };

        _context.User.Add(user);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Kayıt başarılı" });
    }

    [AllowAnonymous]
    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequestDto request)
    {
        if (string.IsNullOrWhiteSpace(request.Username) || string.IsNullOrWhiteSpace(request.Password))
            return BadRequest("Kullanıcı adı ve şifre zorunludur.");

        var user = await _context.User.FirstOrDefaultAsync(u => u.Username == request.Username);
        if (user == null || !PasswordHasher.VerifyPassword(request.Password, user.Password!))
            return Unauthorized("Kullanıcı adı veya şifre hatalı.");

        var token = _tokenService.CreateToken(user);

        return Ok(new
        {
            id = user.ID,
            username = user.Username,
            token = token
        });
    }

    [AllowAnonymous]
    [HttpGet("availability")]
    public async Task<ActionResult> CheckAvailability([FromQuery] string? email, [FromQuery] string? username)
    {
        bool emailExists = false;
        bool usernameExists = false;

        if (!string.IsNullOrWhiteSpace(email))
            emailExists = await _context.User.AnyAsync(u => u.Email == email);

        if (!string.IsNullOrWhiteSpace(username))
            usernameExists = await _context.User.AnyAsync(u => u.Username == username);

        return Ok(new
        {
            isEmailAvailable = !emailExists,
            isUsernameAvailable = !usernameExists
        });
    }

    [Authorize]
    [HttpPost("renew")]
    public async Task<IActionResult> RenewToken()
    {
        var userId = int.Parse(User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "0");
        var user = await _context.User.FindAsync(userId);
        if (user == null) return Unauthorized();

        var newToken = _tokenService.CreateToken(user);
        return Ok(new { token = newToken });
    }

    [AllowAnonymous]
    [HttpPost("google-login")]
    public async Task<IActionResult> GoogleLogin([FromBody] GoogleLoginDto dto)
    {
        if (string.IsNullOrEmpty(dto.Email))
            return BadRequest("Email gerekli");

        var user = await _context.User.FirstOrDefaultAsync(u => u.Email == dto.Email);

        if (user == null)
        {
            // Kullanıcı yok → sadece "yeni kullanıcı" bilgisi döndür
            return Ok(new
            {
                id = 0,
                username = (string)null,
                email = dto.Email,
                name = dto.Name,
                token = (string)null,
                isNewUser = true
            });
        }

        // Kullanıcı var → token üret ve login döndür
        var token = _tokenService.CreateToken(user);

        return Ok(new
        {
            id = user.ID,
            username = user.Username,
            email = user.Email,
            name = dto.Name,
            token,
            isNewUser = false
        });
    }

}