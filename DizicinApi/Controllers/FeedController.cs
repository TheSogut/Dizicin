using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;

[ApiController]
[Route("api/[controller]")]
public class FeedController : ControllerBase
{
    private readonly AppDbContext _context;

    public FeedController(AppDbContext context)
    {
        _context = context;
    }

    private int GetUserIdOrThrow()
    {
        var idValue = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!int.TryParse(idValue, out var userId))
            throw new UnauthorizedAccessException("Kullanıcı ID bulunamadı veya geçersiz.");
        return userId;
    }

    [HttpGet]
    public async Task<IActionResult> GetFeed(
    string filter = "new",
    int page = 1,
    int pageSize = 10)
    {
        int userId;
        try
        {
            userId = GetUserIdOrThrow();
        }
        catch
        {
            return Unauthorized("Kullanıcı giriş yapmamış veya ID geçersiz.");
        }

        // 🎯 Önce DB’den ham veriler alınır
        var postSeriesList = await _context.PostSeries
            .Include(ps => ps.Post)
                .ThenInclude(p => p.User)
            .Include(ps => ps.Post)
                .ThenInclude(p => p.Likes)
            .Include(ps => ps.Post)
                .ThenInclude(p => p.Comments)
            .Include(ps => ps.Post)
                .ThenInclude(p => p.Saves)
            .Include(ps => ps.Series)
            .ToListAsync();

        var postMovieList = await _context.PostMovie
             .Include(pm => pm.Post)
                 .ThenInclude(p => p.User)
             .Include(pm => pm.Post)
                 .ThenInclude(p => p.Likes)
             .Include(pm => pm.Post)
                 .ThenInclude(p => p.Comments)
             .Include(pm => pm.Post)
                 .ThenInclude(p => p.Saves)
             .Include(pm => pm.Movie)
             .ToListAsync();


        var newsList = await _context.News
            .Include(n => n.User)
            .Include(n => n.Likes)
            .Include(n => n.Comments)
            .Include(n => n.Saves)
            .ToListAsync();


        // 🎯 Şimdi C# tarafında FeedDto’ya map et
        var feed = new List<FeedDto>();

        feed.AddRange(postSeriesList.Select(ps => new FeedDto
        {
            Id = ps.Post.ID,
            Type = "series",
            UserId = ps.Post.UserID,
            Username = ps.Post.User.Username,
            UserProfilePhoto = ps.Post.User.ProfilePhoto,
            Content = ps.Post.Content,
            PostDate = ps.Post.PostDate,
            RelativeTime = GetRelativeTime(ps.Post.PostDate),
            SeriesId = ps.Series.ID,
            SeriesTitle = ps.Series.Title,
            SeriesPoster = ps.Series.Poster,
            SeriesCover = ps.Series.CoverPhoto,
            Channel = ps.Series.Channel,
            Photo = null,
            LikeCount = ps.Post.Likes.Count,
            CommentCount = ps.Post.Comments.Count,
            PostCount = _context.PostSeries.Count(x => x.SeriesId == ps.Series.ID),
            IsLiked = ps.Post.Likes.Any(l => l.UserID == userId),
            IsSaved = ps.Post.Saves.Any(s => s.UserID == userId)
        }));

        feed.AddRange(postMovieList.Select(pm => new FeedDto
        {
            Id = pm.Post.ID,
            Type = "movie",
            UserId = pm.Post.UserID,
            Username = pm.Post.User.Username,
            UserProfilePhoto = pm.Post.User.ProfilePhoto,
            Content = pm.Post.Content,
            PostDate = pm.Post.PostDate,
            RelativeTime = GetRelativeTime(pm.Post.PostDate),
            SeriesId = pm.Movie.ID,
            SeriesTitle = pm.Movie.Title,
            SeriesPoster = pm.Movie.Poster,
            SeriesCover = pm.Movie.CoverPhoto,
            Channel = "Film",
            Photo = null,
            LikeCount = pm.Post.Likes.Count,
            CommentCount = pm.Post.Comments.Count,
            PostCount = _context.PostMovie.Count(x => x.MovieId == pm.Movie.ID),
            IsLiked = pm.Post.Likes.Any(l => l.UserID == userId),
            IsSaved = pm.Post.Saves.Any(s => s.UserID == userId)
        }));

        feed.AddRange(newsList.Select(n => new FeedDto
        {
            Id = n.ID,
            Type = "news",
            UserId = n.UserID,
            Username = n.User.Username,
            UserProfilePhoto = n.User.ProfilePhoto,
            Content = n.Content,
            PostDate = n.PublishDate,
            RelativeTime = GetRelativeTime(n.PublishDate),
            SeriesId = null,
            SeriesTitle = null,
            SeriesPoster = null,
            SeriesCover = null,
            Channel = null,
            Photo = n.Photo,
            LikeCount = n.Likes.Count,
            CommentCount = n.Comments.Count,
            PostCount = 0,
            IsLiked = n.Likes.Any(l => l.UserID == userId),
            IsSaved = n.Saves.Any(s => s.UserID == userId)
        }));

        // 📌 Filtreleme
        if (filter == "new")
            feed = feed.OrderByDescending(x => x.PostDate).ToList();
        else if (filter == "popular")
            feed = feed.OrderByDescending(x => (x.LikeCount * 2) + x.CommentCount).ToList();
        else if (filter == "following")
        {
            var followingIds = await _context.UserFollow
                .Where(f => f.FollowerID == userId)
                .Select(f => f.FollowingID)
                .ToListAsync();

            feed = feed.Where(x => followingIds.Contains(x.UserId))
                       .OrderByDescending(x => x.PostDate)
                       .ToList();
        }

        // 📌 Sayfalama
        var feedList = feed
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToList();

        return Ok(feedList);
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

}