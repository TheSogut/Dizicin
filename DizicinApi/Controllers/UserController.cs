using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/[controller]")]
public class UserController : ControllerBase
{
    private readonly AppDbContext _context;

    public UserController(AppDbContext context)
    {
        _context = context;
    }

    [Authorize]
    [HttpGet("{userId}")]
    public async Task<ActionResult<UserProfileDto>> GetProfile(int userId)
    {
        var user = await _context.User.FindAsync(userId);
        if (user == null) return NotFound();

        var followersCount = await _context.UserFollow.CountAsync(f => f.FollowingID == userId);
        var followingCount = await _context.UserFollow.CountAsync(f => f.FollowerID == userId);

        // ✅ Login olan kullanıcı ID'sini al
        var currentUserIdClaim = User.FindFirst(ClaimTypes.NameIdentifier);
        int? currentUserId = currentUserIdClaim != null ? int.Parse(currentUserIdClaim.Value) : (int?)null;

        // ✅ Takip ediyor mu kontrol et
        bool isFollowing = await _context.UserFollow
            .AnyAsync(f => f.FollowerID == currentUserId && f.FollowingID == userId);

        var dto = new UserProfileDto
        {
            UserID = userId,
            FullName = $"{user.FirstName} {user.LastName}",
            Username = user.Username,
            ProfilePhoto = user.ProfilePhoto,
            CoverPhoto = user.CoverPhoto,
            Biography = user.Biography,
            RegisterDateFormatted = user.RegisterDate.ToString("MMMM yyyy", new CultureInfo("tr-TR")),
            FollowersCount = followersCount,
            FollowingCount = followingCount,
            Email = user.Email,
            Gender = user.Gender,
            IsFollowing = isFollowing // ✅ yeni sütun eklenmeden response’ta dönüyor
        };

        return Ok(dto);
    }


    [Authorize]
    [HttpGet("{userId}/series")]
    public async Task<ActionResult<IEnumerable<SeriesItemDto>>> GetSeriesByUser(
        int userId,
        [FromQuery] string? status = null)
    {
        IQueryable<UserSeries> q = _context.UserSeries.Where(x => x.UserID == userId);

        if (!string.IsNullOrWhiteSpace(status))
        {
            // Hem isimle hem ID ile filtre desteklenir
            if (int.TryParse(status, out var statusId))
            {
                q = q.Where(x => x.WatchStatusID == statusId);
            }
            else
            {
                var normalized = status.Trim().ToLowerInvariant();
                var map = new Dictionary<string, int>
                {
                    { "watched", (int)WatchStatuss.Watched },
                    { "watching", (int)WatchStatuss.Watching },
                    { "plantowatch", (int)WatchStatuss.PlanToWatch },
                    { "dropped", (int)WatchStatuss.Dropped },
                    // Türkçe alias
                    { "izledikleri", (int)WatchStatuss.Watched },
                    { "şuanizledikleri", (int)WatchStatuss.Watching },
                    { "su an izledikleri", (int)WatchStatuss.Watching },
                    { "şuan izledikleri", (int)WatchStatuss.Watching },
                    { "izleyecekleri", (int)WatchStatuss.PlanToWatch },
                    { "yarımbıraktıkları", (int)WatchStatuss.Dropped },
                    { "yarim biraktiklari", (int)WatchStatuss.Dropped },
                };

                if (map.TryGetValue(normalized, out var mappedId))
                    q = q.Where(x => x.WatchStatusID == mappedId);
            }
        }

        var result = await q
            .Join(_context.Series,
                us => us.SeriesID,
                s => s.ID,
                (us, s) => new SeriesItemDto
                {
                    Id = s.ID,
                    Name = s.Title,
                    Role = $"{s.StartDate.ToString("yyyy") ?? ""} - {s.EndDate!.Value.ToString("yyyy") ?? ""}",
                    Image = s.Poster
                })
            .ToListAsync();

        return Ok(result);
    }

    // Gruplanmış liste: /api/user/{userId}/series/grouped
    [Authorize]
    [HttpGet("{userId}/series/grouped")]
    public async Task<ActionResult<IEnumerable<SeriesGroupDto>>> GetSeriesByUserGrouped(int userId)
    {
        var raw = await _context.UserSeries
            .Where(x => x.UserID == userId)
            .Join(_context.Series,
                us => us.SeriesID,
                s => s.ID,
                (us, s) => new
                {
                    us.WatchStatusID,
                    Item = new SeriesItemDto
                    {
                        Id = s.ID,
                        Name = s.Title,
                        Role = $"{s.StartDate.ToString("yyyy") ?? ""} - {s.EndDate!.Value.ToString("yyyy") ?? ""}",
                        Image = s.Poster
                    }
                })
            .ToListAsync();

        var grouped = raw
            .GroupBy(x => x.WatchStatusID)
            .Select(g => new SeriesGroupDto
            {
                StatusId = g.Key,
                Status = WatchStatusHelper.ToDisplayName(g.Key),
                Items = g.Select(x => x.Item).ToList()
            })
            .OrderBy(g => g.StatusId)
            .ToList();

        return Ok(grouped);
    }

    [Authorize]
    [HttpGet("{userId}/films")]
    public async Task<ActionResult<IEnumerable<SeriesItemDto>>> GetMoviesByUser(
        int userId,
        [FromQuery] string? status = null)
    {
        IQueryable<UserMovie> q = _context.UserMovie.Where(x => x.UserID == userId);

        if (!string.IsNullOrWhiteSpace(status))
        {
            // Hem isimle hem ID ile filtre desteklenir
            if (int.TryParse(status, out var statusId))
            {
                q = q.Where(x => x.WatchStatusID == statusId);
            }
            else
            {
                var normalized = status.Trim().ToLowerInvariant();
                var map = new Dictionary<string, int>
                {
                    { "watched", (int)WatchStatuss.Watched },
                    { "watching", (int)WatchStatuss.Watching },
                    { "plantowatch", (int)WatchStatuss.PlanToWatch },
                    { "dropped", (int)WatchStatuss.Dropped },
                    // Türkçe alias
                    { "izledikleri", (int)WatchStatuss.Watched },
                    { "şuanizledikleri", (int)WatchStatuss.Watching },
                    { "su an izledikleri", (int)WatchStatuss.Watching },
                    { "şuan izledikleri", (int)WatchStatuss.Watching },
                    { "izleyecekleri", (int)WatchStatuss.PlanToWatch },
                    { "yarımbıraktıkları", (int)WatchStatuss.Dropped },
                    { "yarim biraktiklari", (int)WatchStatuss.Dropped },
                };

                if (map.TryGetValue(normalized, out var mappedId))
                    q = q.Where(x => x.WatchStatusID == mappedId);
            }
        }

        var result = await q
            .Join(_context.Movie,
                us => us.MovieID,
                s => s.ID,
                (us, s) => new SeriesItemDto
                {
                    Id = s.ID,
                    Name = s.Title,
                    Role = $"{s.ReleaseDate.ToString("yyyy") ?? ""}",
                    Image = s.Poster
                })
            .ToListAsync();

        return Ok(result);
    }
    [Authorize]
    [HttpGet("{userId}/films/grouped")]
    public async Task<ActionResult<IEnumerable<SeriesGroupDto>>> GetMovieByUserGrouped(int userId)
    {
        var raw = await _context.UserMovie
            .Where(x => x.UserID == userId)
            .Join(_context.Movie,
                us => us.MovieID,
                s => s.ID,
                (us, s) => new
                {
                    us.WatchStatusID,
                    Item = new SeriesItemDto
                    {
                        Id = s.ID,
                        Name = s.Title,
                        Role = $"{s.ReleaseDate.ToString("yyyy") ?? ""} ",
                        Image = s.Poster
                    }
                })
            .ToListAsync();

        var grouped = raw
            .GroupBy(x => x.WatchStatusID)
            .Select(g => new SeriesGroupDto
            {
                StatusId = g.Key,
                Status = WatchStatusHelper.ToDisplayName(g.Key),
                Items = g.Select(x => x.Item).ToList()
            })
            .OrderBy(g => g.StatusId)
            .ToList();

        return Ok(grouped);
    }
    private int? GetCurrentUserId()
    {
        if (User.Identity != null && User.Identity.IsAuthenticated)
        {
            var claim = User.FindFirst(ClaimTypes.NameIdentifier);
            if (claim != null && int.TryParse(claim.Value, out int userId))
            {
                return userId;
            }
        }
        return null;
    }

    public class UpdateProfileDto
    {
        public string Username { get; set; } = null!;
        public string Email { get; set; } = null!;
        public string? Biography { get; set; }
        public string? Gender { get; set; }
        public string? ProfilePhoto { get; set; } // Base64
        public string? CoverPhoto { get; set; }   // Base64
    }

    [Authorize]
    [HttpPut("update")]
    public async Task<IActionResult> UpdateProfile([FromBody] UpdateProfileDto dto)
    {
        var userId = GetCurrentUserId();
        if (!userId.HasValue) return Unauthorized();

        var user = await _context.User.FirstOrDefaultAsync(u => u.ID == userId.Value);
        if (user == null) return NotFound("User not found");

        // username kontrol
        var usernameExists = await _context.User
            .AnyAsync(u => u.Username == dto.Username && u.ID != userId.Value);
        if (usernameExists)
            return BadRequest(new { message = "Kullanıcı adı zaten alınmış" });

        // email kontrol
        var emailExists = await _context.User
            .AnyAsync(u => u.Email == dto.Email && u.ID != userId.Value);
        if (emailExists)
            return BadRequest(new { message = "E-posta zaten alınmış" });

        // güncelle
        user.Username = dto.Username;
        user.Email = dto.Email;
        user.Biography = dto.Biography;
        user.Gender = dto.Gender!;
        user.ProfilePhoto = dto.ProfilePhoto;
        user.CoverPhoto = dto.CoverPhoto;

        await _context.SaveChangesAsync();

        return Ok(new { message = "Profil güncellendi" });
    }
}
