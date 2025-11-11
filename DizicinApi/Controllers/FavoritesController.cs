using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.DTOs;

[ApiController]
[Route("api/[controller]")]
public class FavoritesController : ControllerBase
{
    private readonly AppDbContext _context;
    public FavoritesController(AppDbContext context) => _context = context;

    private int GetUserIdOrThrow()
    {
        var idValue = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!int.TryParse(idValue, out var userId))
            throw new UnauthorizedAccessException("Kullanıcı ID bulunamadı.");
        return userId;
    }

    [HttpGet("liked")]
    public async Task<IActionResult> GetLiked(int page = 1, int pageSize = 6)
    {
        int userId = GetUserIdOrThrow();

        var likedPosts = await _context.UserPostLike
            .Where(l => l.UserID == userId)
            .Include(l => l.Post)
                .ThenInclude(p => p.User)
            .Include(l => l.Post.PostSeries).ThenInclude(ps => ps.Series)
            .Include(l => l.Post.PostMovies).ThenInclude(pm => pm.Movie)
            .Include(l => l.Post.Likes)
            .Include(l => l.Post.Comments)
            .Include(l => l.Post.Saves)
            .Select(l => l.Post)
            .ToListAsync();

        var likedNews = await _context.UserNewsLike
            .Where(l => l.UserID == userId)
            .Include(l => l.News)
                .ThenInclude(n => n.User)
            .Include(l => l.News.Likes)
            .Include(l => l.News.Comments)
            .Include(l => l.News.Saves)
            .Select(l => l.News)
            .ToListAsync();

        var all = likedPosts
            .Select(p => FeedMapper.MapPost(p, userId))
            .Concat(likedNews.Select(n => FeedMapper.MapNews(n, userId)))
            .OrderByDescending(x => x.PostDate);

        var paged = all.Skip((page - 1) * pageSize).Take(pageSize);
        return Ok(paged);
    }

    [HttpGet("saved")]
    public async Task<IActionResult> GetSaved(int page = 1, int pageSize = 6)
    {
        int userId = GetUserIdOrThrow();

        var savedPosts = await _context.UserPostSave
            .Where(s => s.UserID == userId)
            .Include(s => s.Post)
                .ThenInclude(p => p.User)
            .Include(s => s.Post.PostSeries).ThenInclude(ps => ps.Series)
            .Include(s => s.Post.PostMovies).ThenInclude(pm => pm.Movie)
            .Include(s => s.Post.Likes)
            .Include(s => s.Post.Comments)
            .Include(s => s.Post.Saves)
            .Select(s => s.Post)
            .ToListAsync();

        var savedNews = await _context.UserNewsSave
            .Where(s => s.UserID == userId)
            .Include(s => s.News)
                .ThenInclude(n => n.User)
            .Include(s => s.News.Likes)
            .Include(s => s.News.Comments)
            .Include(s => s.News.Saves)
            .Select(s => s.News)
            .ToListAsync();

        var all = savedPosts
            .Select(p => FeedMapper.MapPost(p, userId))
            .Concat(savedNews.Select(n => FeedMapper.MapNews(n, userId)))
            .OrderByDescending(x => x.PostDate);

        var paged = all.Skip((page - 1) * pageSize).Take(pageSize);
        return Ok(paged);
    }
}
