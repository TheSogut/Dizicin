using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/[controller]")]
public class PostsController : ControllerBase
{
    private readonly AppDbContext _context;
    public PostsController(AppDbContext context)
    {
        _context = context;
    }

    private int? GetCurrentUserId()
    {
        if (User?.Identity != null && User.Identity.IsAuthenticated)
        {
            var idClaim = User.FindFirst(ClaimTypes.NameIdentifier);
            if (idClaim != null && int.TryParse(idClaim.Value, out var parsedId))
            {
                return parsedId;
            }
        }
        return null;
    }

    [HttpGet("movies")]
    public async Task<ActionResult<IEnumerable<PostDto>>> GetMoviePosts(int page = 1, int pageSize = 5)
    {
        var currentUserId = GetCurrentUserId();

        var posts = await _context.PostMovie
            .Join(_context.Post, pm => pm.PostId, post => post.ID, (pm, post) => new { pm, post })
            .Join(_context.Movie, x => x.pm.MovieId, movie => movie.ID, (x, movie) => new { x.post, movie })
            .Join(_context.User, x => x.post.UserID, user => user.ID, (x, user) => new PostDto
            {
                Id = x.post.ID,
                UserId = x.post.UserID,
                SeriesId = x.movie.ID,
                PostDate = x.post.PostDate,
                RelativeTime = GetRelativeTime(x.post.PostDate),
                Content = x.post.Content,
                Username = user.Username ?? "Bilinmeyen Kullanıcı",
                UserProfilePhoto = user.ProfilePhoto,
                SeriesTitle = x.movie.Title,
                SeriesPoster = x.movie.Poster,
                SeriesCover = x.movie.CoverPhoto,
                Channel = "Film"
            })
            .OrderByDescending(p => p.PostDate)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        // Count’ları topluca çekelim (N+1 fix)
        var postIds = posts.Select(p => p.Id).ToList();
        var likeCounts = await _context.UserPostLike.Where(l => postIds.Contains(l.PostID))
            .GroupBy(l => l.PostID)
            .Select(g => new { PostId = g.Key, Count = g.Count() })
            .ToListAsync();

        var commentCounts = await _context.UserPostComment.Where(c => postIds.Contains(c.PostID))
            .GroupBy(c => c.PostID)
            .Select(g => new { PostId = g.Key, Count = g.Count() })
            .ToListAsync();

        var moviePostCounts = await _context.PostMovie
            .Where(pm => posts.Select(p => p.SeriesId).Contains(pm.MovieId))
            .GroupBy(pm => pm.MovieId)
            .Select(g => new { MovieId = g.Key, Count = g.Count() })
            .ToListAsync();

        foreach (var p in posts)
        {
            p.likeCount = likeCounts.FirstOrDefault(x => x.PostId == p.Id)?.Count ?? 0;
            p.commentCount = commentCounts.FirstOrDefault(x => x.PostId == p.Id)?.Count ?? 0;
            p.postCount = moviePostCounts.FirstOrDefault(x => x.MovieId == p.SeriesId)?.Count ?? 0;
        }

        await SetUserInteractions(posts, currentUserId);
        return Ok(posts);
    }

    [HttpGet("series")]
    public async Task<ActionResult<IEnumerable<PostDto>>> GetSeriesPosts(int page = 1, int pageSize = 5)
    {
        var currentUserId = GetCurrentUserId();

        var posts = await _context.Post
            .Join(_context.PostSeries, post => post.ID, ps => ps.PostId, (post, ps) => new { post, ps })
            .Join(_context.Series, x => x.ps.SeriesId, series => series.ID, (x, series) => new { x.post, series })
            .Join(_context.User, x => x.post.UserID, user => user.ID, (x, user) => new PostDto
            {
                Id = x.post.ID,
                UserId = x.post.UserID,
                SeriesId = x.series.ID,
                PostDate = x.post.PostDate,
                RelativeTime = GetRelativeTime(x.post.PostDate),
                Content = x.post.Content,
                Username = user.Username ?? "Bilinmeyen Kullanıcı",
                UserProfilePhoto = user.ProfilePhoto,
                SeriesTitle = x.series.Title,
                SeriesPoster = x.series.Poster,
                SeriesCover = x.series.CoverPhoto,
                Channel = x.series.Channel
            })
            .OrderByDescending(p => p.PostDate)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        // Count’lar (N+1 fix)
        var postIds = posts.Select(p => p.Id).ToList();
        var likeCounts = await _context.UserPostLike.Where(l => postIds.Contains(l.PostID))
            .GroupBy(l => l.PostID)
            .Select(g => new { PostId = g.Key, Count = g.Count() })
            .ToListAsync();

        var commentCounts = await _context.UserPostComment.Where(c => postIds.Contains(c.PostID))
            .GroupBy(c => c.PostID)
            .Select(g => new { PostId = g.Key, Count = g.Count() })
            .ToListAsync();

        var seriesPostCounts = await _context.PostSeries
            .Where(ps => posts.Select(p => p.SeriesId).Contains(ps.SeriesId))
            .GroupBy(ps => ps.SeriesId)
            .Select(g => new { SeriesId = g.Key, Count = g.Count() })
            .ToListAsync();

        foreach (var p in posts)
        {
            p.likeCount = likeCounts.FirstOrDefault(x => x.PostId == p.Id)?.Count ?? 0;
            p.commentCount = commentCounts.FirstOrDefault(x => x.PostId == p.Id)?.Count ?? 0;
            p.postCount = seriesPostCounts.FirstOrDefault(x => x.SeriesId == p.SeriesId)?.Count ?? 0;
        }

        await SetUserInteractions(posts, currentUserId);
        return Ok(posts);
    }
    [HttpGet("series/{seriesId}")]
    public async Task<ActionResult<IEnumerable<PostDto>>> GetPostsBySeries(int seriesId, int page = 1, int pageSize = 5)
    {
        var currentUserId = GetCurrentUserId();

        var posts = await _context.PostSeries
            .Where(ps => ps.SeriesId == seriesId)
            .Join(_context.Post, ps => ps.PostId, post => post.ID, (ps, post) => new { ps, post })
            .OrderByDescending(x => x.post.PostDate)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Join(_context.Series, x => x.ps.SeriesId, series => series.ID, (x, series) => new { x.post, series })
            .Join(_context.User, x => x.post.UserID, user => user.ID, (x, user) => new PostDto
            {
                Id = x.post.ID,
                UserId = x.post.UserID,
                SeriesId = x.series.ID,
                PostDate = x.post.PostDate,
                RelativeTime = GetRelativeTime(x.post.PostDate),
                Content = x.post.Content,
                Username = user.Username,
                UserProfilePhoto = user.ProfilePhoto,
                SeriesTitle = x.series.Title,
                SeriesPoster = x.series.Poster,
                SeriesCover = x.series.CoverPhoto,
                Channel = x.series.Channel,
                postCount = _context.PostSeries.Count(ps => ps.SeriesId == x.series.ID),
                likeCount = _context.UserPostLike.Count(l => l.PostID == x.post.ID),
                commentCount = _context.UserPostComment.Count(c => c.PostID == x.post.ID)
            })
            .ToListAsync();

        await SetUserInteractions(posts, currentUserId);
        return Ok(posts);
    }

    [HttpGet("user/{userId}/posts")]
    public async Task<ActionResult<IEnumerable<PostDto>>> GetPostsByUser(int userId, int page = 1, int pageSize = 5)
    {
        var currentUserId = GetCurrentUserId();
        var skip = (page - 1) * pageSize;

        // Dizi gönderileri
        var seriesPosts = await _context.Post
            .Where(p => p.UserID == userId)
            .Join(_context.PostSeries, post => post.ID, ps => ps.PostId, (post, ps) => new { post, ps })
            .Join(_context.Series, x => x.ps.SeriesId, series => series.ID, (x, series) => new { x.post, series })
            .Join(_context.User, x => x.post.UserID, user => user.ID, (x, user) => new PostDto
            {
                Id = x.post.ID,
                UserId = x.post.UserID,
                SeriesId = x.series.ID,
                PostDate = x.post.PostDate,
                RelativeTime = GetRelativeTime(x.post.PostDate),
                Content = x.post.Content,
                Username = user.Username ?? "Bilinmeyen Kullanıcı",
                UserProfilePhoto = user.ProfilePhoto,
                SeriesTitle = x.series.Title,
                SeriesPoster = x.series.Poster,
                SeriesCover = x.series.CoverPhoto,
                Channel = x.series.Channel,
                postCount = _context.PostSeries.Count(ps => ps.SeriesId == x.series.ID),
                likeCount = _context.UserPostLike.Count(l => l.PostID == x.post.ID),
                commentCount = _context.UserPostComment.Count(c => c.PostID == x.post.ID)
            })
            .ToListAsync();

        // Film gönderileri
        var moviePosts = await _context.PostMovie
            .Where(pm => _context.Post.Any(p => p.ID == pm.PostId && p.UserID == userId))
            .Join(_context.Post, pm => pm.PostId, post => post.ID, (pm, post) => new { pm, post })
            .Join(_context.Movie, x => x.pm.MovieId, movie => movie.ID, (x, movie) => new { x.post, movie })
            .Join(_context.User, x => x.post.UserID, user => user.ID, (x, user) => new PostDto
            {
                Id = x.post.ID,
                UserId = x.post.UserID,
                SeriesId = x.movie.ID,
                PostDate = x.post.PostDate,
                RelativeTime = GetRelativeTime(x.post.PostDate),
                Content = x.post.Content,
                Username = user.Username ?? "Bilinmeyen Kullanıcı",
                UserProfilePhoto = user.ProfilePhoto,
                SeriesTitle = x.movie.Title,
                SeriesPoster = x.movie.Poster,
                SeriesCover = x.movie.CoverPhoto,
                Channel = "Film",
                postCount = _context.PostMovie.Count(pm => pm.MovieId == x.movie.ID),
                likeCount = _context.UserPostLike.Count(l => l.PostID == x.post.ID),
                commentCount = _context.UserPostComment.Count(c => c.PostID == x.post.ID)
            })
            .ToListAsync();

        // Birleştir, tarihe göre sırala, sayfala
        var allPosts = seriesPosts.Concat(moviePosts)
            .OrderByDescending(p => p.PostDate)
            .Skip(skip)
            .Take(pageSize)
            .ToList();

        await SetUserInteractions(allPosts, currentUserId);
        return Ok(allPosts);
    }

    [HttpGet("movie/{movieId}")]
    public async Task<ActionResult<IEnumerable<PostDto>>> GetPostsByMovie(int movieId, int page = 1, int pageSize = 5)
    {
        var currentUserId = GetCurrentUserId();

        var posts = await _context.PostMovie
            .Where(pm => pm.MovieId == movieId)
            .Join(_context.Post, pm => pm.PostId, post => post.ID, (pm, post) => new { pm, post })
            .OrderByDescending(x => x.post.PostDate)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Join(_context.Movie, x => x.pm.MovieId, movie => movie.ID, (x, movie) => new { x.post, movie })
            .Join(_context.User, x => x.post.UserID, user => user.ID, (x, user) => new PostDto
            {
                Id = x.post.ID,
                UserId = x.post.UserID,
                SeriesId = x.movie.ID,
                PostDate = x.post.PostDate,
                RelativeTime = GetRelativeTime(x.post.PostDate),
                Content = x.post.Content,
                Username = user.Username,
                UserProfilePhoto = user.ProfilePhoto,
                SeriesTitle = x.movie.Title,
                SeriesPoster = x.movie.Poster,
                SeriesCover = x.movie.CoverPhoto,
                Channel = "Film",
                postCount = _context.PostMovie.Count(pm => pm.MovieId == x.movie.ID),
                likeCount = _context.UserPostLike.Count(l => l.PostID == x.post.ID),
                commentCount = _context.UserPostComment.Count(c => c.PostID == x.post.ID)
            })
            .ToListAsync();

        await SetUserInteractions(posts, currentUserId);
        return Ok(posts);
    }
    [Authorize]
    [HttpPost("{postId}/like")]
    public async Task<IActionResult> ToggleLike(int postId)
    {
        var currentUserId = GetCurrentUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        var existing = await _context.UserPostLike
            .FirstOrDefaultAsync(l => l.PostID == postId && l.UserID == currentUserId.Value);

        if (existing != null)
            _context.UserPostLike.Remove(existing);
        else
            _context.UserPostLike.Add(new UserPostLike { PostID = postId, UserID = currentUserId.Value });

        await _context.SaveChangesAsync();
        return Ok(new { success = true });
    }

    [Authorize]
    [HttpPost("{postId}/save")]
    public async Task<IActionResult> ToggleSave(int postId)
    {
        var currentUserId = GetCurrentUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        var existing = await _context.UserPostSave
            .FirstOrDefaultAsync(s => s.PostID == postId && s.UserID == currentUserId.Value);

        if (existing != null)
            _context.UserPostSave.Remove(existing);
        else
            _context.UserPostSave.Add(new UserPostSave { PostID = postId, UserID = currentUserId.Value });

        await _context.SaveChangesAsync();
        return Ok(new { success = true });
    }


    private async Task SetUserInteractions(List<PostDto> posts, int? currentUserId)
    {
        if (!currentUserId.HasValue || !posts.Any()) return;

        var postIds = posts.Select(p => p.Id).ToList();

        var likedPostIds = await _context.UserPostLike
            .Where(l => l.UserID == currentUserId.Value && postIds.Contains(l.PostID))
            .Select(l => l.PostID)
            .ToListAsync();

        var savedPostIds = await _context.UserPostSave
            .Where(s => s.UserID == currentUserId.Value && postIds.Contains(s.PostID))
            .Select(s => s.PostID)
            .ToListAsync();

        foreach (var post in posts)
        {
            post.isLiked = likedPostIds.Contains(post.Id);
            post.isSaved = savedPostIds.Contains(post.Id);
        }
    }
    [Authorize]
    [HttpPost]
    public async Task<IActionResult> CreatePost([FromBody] CreatePostDto dto)
    {
        var currentUserId = GetCurrentUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        // Önce Post tablosuna kaydet
        var post = new Post
        {
            UserID = currentUserId.Value,
            Content = dto.Content,
            PostDate = DateTime.UtcNow
        };

        _context.Post.Add(post);
        await _context.SaveChangesAsync(); // Post ID üretilsin

        // İlişkilendirme (dizi veya film)
        if (dto.SeriesId.HasValue)
        {
            var postSeries = new PostSeries
            {
                PostId = post.ID,
                SeriesId = dto.SeriesId.Value
            };
            _context.PostSeries.Add(postSeries);
        }
        else if (dto.MovieId.HasValue)
        {
            var postMovie = new PostMovie
            {
                PostId = post.ID,
                MovieId = dto.MovieId.Value
            };
            _context.PostMovie.Add(postMovie);
        }

        await _context.SaveChangesAsync();

        return Ok(new { success = true, postId = post.ID });
    }

    [HttpGet("search")]
    public async Task<IActionResult> Search(string query)
    {
        var series = await _context.Series
            .Where(s => s.Title.Contains(query))
            .ToListAsync();
        var movies = await _context.Movie
            .Where(m => m.Title.Contains(query))
            .ToListAsync();
        return Ok(new { series, movies });
    }
    [Authorize]
    [HttpDelete("{postId}")]
    public async Task<IActionResult> DeletePost(int postId)
    {
        var currentUserId = GetCurrentUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        var post = await _context.Post
            .Include(p => p.PostSeries)
            .Include(p => p.PostMovies)
            .FirstOrDefaultAsync(p => p.ID == postId);

        if (post == null)
            return NotFound(new { message = "Post bulunamadı." });

        if (post.UserID != currentUserId.Value)
            return Forbid("Bu postu silemezsiniz.");

        try
        {
            _context.Post.Remove(post);
            await _context.SaveChangesAsync();
            return Ok(new { success = true });
        }
        catch (DbUpdateConcurrencyException)
        {
            return Conflict(new { message = "Post zaten silinmiş veya başka bir işlem tarafından değiştirilmiş." });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = $"Beklenmeyen hata: {ex.Message}" });
        }
    }

    [Authorize]
    [HttpPost("{postId}/report")]
    public async Task<IActionResult> ReportPost(int postId, [FromBody] ReportDto dto)
    {
        var currentUserId = GetCurrentUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        var post = await _context.Post.FindAsync(postId);
        if (post == null)
            return NotFound(new { message = "Post bulunamadı." });

        var report = new PostReport
        {
            PostID = postId,
            UserID = currentUserId.Value,
            Reason = dto.Reason
        };

        _context.PostReport.Add(report);
        await _context.SaveChangesAsync();

        return Ok(new { success = true });
    }
    [Authorize]
    [HttpPut("{postId}")]
    public async Task<IActionResult> UpdatePost(int postId, [FromBody] UpdatePostDto dto)
    {
        var currentUserId = GetCurrentUserId();
        if (!currentUserId.HasValue)
            return Unauthorized();

        var post = await _context.Post.FindAsync(postId);
        if (post == null)
            return NotFound();

        if (post.UserID != currentUserId.Value)
            return Forbid();

        post.Content = dto.Content;

        // Eski ilişkileri temizle, yenisini ekle
        var existingPs = await _context.PostSeries.FirstOrDefaultAsync(p => p.PostId == postId);
        var existingPm = await _context.PostMovie.FirstOrDefaultAsync(p => p.PostId == postId);

        if (dto.MovieId.HasValue)
        {
            if (existingPs != null) _context.PostSeries.Remove(existingPs);

            if (existingPm != null) existingPm.MovieId = dto.MovieId.Value;
            else _context.PostMovie.Add(new PostMovie { PostId = postId, MovieId = dto.MovieId.Value });
        }
        else if (dto.SeriesId.HasValue)
        {
            if (existingPm != null) _context.PostMovie.Remove(existingPm);

            if (existingPs != null) existingPs.SeriesId = dto.SeriesId.Value;
            else _context.PostSeries.Add(new PostSeries { PostId = postId, SeriesId = dto.SeriesId.Value });
        }

        await _context.SaveChangesAsync();
        return Ok(post);
    }

    private static string GetRelativeTime(DateTime dateTime)
    {
        var ts = DateTime.UtcNow - dateTime;

        if (ts.TotalSeconds < 60)
            return $"{(int)ts.TotalSeconds} saniye önce";
        if (ts.TotalMinutes < 60)
            return $"{(int)ts.TotalMinutes} dakika önce";
        if (ts.TotalHours < 24)
            return $"{(int)ts.TotalHours} saat önce";
        if (ts.TotalDays < 30)
            return $"{(int)ts.TotalDays} gün önce";
        if (ts.TotalDays < 365)
            return $"{(int)(ts.TotalDays / 30)} ay önce";
        else
            return $"{(int)(ts.TotalDays / 365)} yıl önce";
    }

    // DTO
    public class UpdatePostDto
    {
        public string? Content { get; set; }
        public int? MovieId { get; set; }
        public int? SeriesId { get; set; }
    }


    // DTO
    public class ReportDto
    {
        public string Reason { get; set; } = "";
    }

}
