using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;
using SeriesAppApi.Models.Dto;

namespace SeriesAppApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class NewsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public NewsController(AppDbContext context)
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

        [HttpGet]
        public async Task<ActionResult<IEnumerable<NewsDto>>> GetNews(int page = 1, int pageSize = 5)
        {
            var currentUserId = GetCurrentUserId();
            var skip = (page - 1) * pageSize;

            var rawNews = await _context.News
                .Join(_context.User,
                      news => news.UserID,
                      user => user.ID,
                      (news, user) => new
                      {
                          Id = news.ID,
                          Username = user.Username ?? "Bilinmeyen Kullanıcı",
                          ProfilePhoto = user.ProfilePhoto,
                          Content = news.Content ?? "",
                          Photo = news.Photo,
                          PublishDate = news.PublishDate
                      })
                .OrderByDescending(n => n.PublishDate)
                .Skip(skip)
                .Take(pageSize)
                .ToListAsync();

            var newsList = rawNews
                .Select(n => new NewsDto
                {
                    Id = n.Id,
                    Username = n.Username,
                    ProfilePhoto = n.ProfilePhoto,
                    Content = n.Content,
                    Photo = n.Photo,
                    TimeAgo = GetTimeAgo(n.PublishDate),
                    likeCount = _context.UserNewsLike.Count(l => l.NewsID == n.Id),
                    commentCount = _context.UserNewsComment.Count(c => c.NewsID == n.Id),
                    isLiked = false, // default değer
                    isSaved = false  // default değer
                })
                .ToList();

            await SetUserInteractions(newsList, currentUserId);

            return Ok(newsList);
        }

        [HttpGet("series/{seriesId}")]
        public async Task<ActionResult<IEnumerable<NewsDto>>> GetNewsBySeries(int seriesId, int page = 1, int pageSize = 5)
        {
            var currentUserId = GetCurrentUserId();
            var skip = (page - 1) * pageSize;

            var rawNews = await _context.SeriesNews
                .Where(sn => sn.SeriesID == seriesId)
                .Join(_context.News, sn => sn.NewsID, news => news.ID, (sn, news) => news)
                .Join(_context.User, news => news.UserID, user => user.ID, (news, user) => new
                {
                    Id = news.ID,
                    Username = user.Username ?? "Bilinmeyen Kullanıcı",
                    ProfilePhoto = user.ProfilePhoto,
                    Content = news.Content ?? "",
                    Photo = news.Photo,
                    PublishDate = news.PublishDate
                })
                .OrderByDescending(n => n.PublishDate)
                .Skip(skip)
                .Take(pageSize)
                .ToListAsync();

            var newsList = rawNews
                .Select(n => new NewsDto
                {
                    Id = n.Id,
                    Username = n.Username,
                    ProfilePhoto = n.ProfilePhoto,
                    Content = n.Content,
                    Photo = n.Photo,
                    TimeAgo = GetTimeAgo(n.PublishDate),
                    likeCount = _context.UserNewsLike.Count(l => l.NewsID == n.Id),
                    commentCount = _context.UserNewsComment.Count(c => c.NewsID == n.Id),
                    isLiked = false,
                    isSaved = false
                })
                .ToList();

            await SetUserInteractions(newsList, currentUserId);

            return Ok(newsList);
        }
        [HttpGet("actor/{actorId}")]
        public async Task<ActionResult<IEnumerable<NewsDto>>> GetNewsByActor(int actorId, int page = 1, int pageSize = 5)
        {
            var currentUserId = GetCurrentUserId();
            var skip = (page - 1) * pageSize;

            var rawNews = await _context.ActorNews
                .Where(sn => sn.ActorID == actorId)
                .Join(_context.News, sn => sn.NewsID, news => news.ID, (sn, news) => news)
                .Join(_context.User, news => news.UserID, user => user.ID, (news, user) => new
                {
                    Id = news.ID,
                    Username = user.Username ?? "Bilinmeyen Kullanıcı",
                    ProfilePhoto = user.ProfilePhoto,
                    Content = news.Content ?? "",
                    Photo = news.Photo,
                    PublishDate = news.PublishDate
                })
                .OrderByDescending(n => n.PublishDate)
                .Skip(skip)
                .Take(pageSize)
                .ToListAsync();

            var newsList = rawNews
                .Select(n => new NewsDto
                {
                    Id = n.Id,
                    Username = n.Username,
                    ProfilePhoto = n.ProfilePhoto,
                    Content = n.Content,
                    Photo = n.Photo,
                    TimeAgo = GetTimeAgo(n.PublishDate),
                    likeCount = _context.UserNewsLike.Count(l => l.NewsID == n.Id),
                    commentCount = _context.UserNewsComment.Count(c => c.NewsID == n.Id),
                    isLiked = false,
                    isSaved = false
                })
                .ToList();

            await SetUserInteractions(newsList, currentUserId);

            return Ok(newsList);
        }
        [HttpGet("staff/{staffId}")]
        public async Task<ActionResult<IEnumerable<NewsDto>>> GetNewsByStaff(int staffId, int page = 1, int pageSize = 5)
        {
            var currentUserId = GetCurrentUserId();
            var skip = (page - 1) * pageSize;

            var rawNews = await _context.StaffNews
                .Where(sn => sn.StaffID == staffId)
                .Join(_context.News, sn => sn.NewsID, news => news.ID, (sn, news) => news)
                .Join(_context.User, news => news.UserID, user => user.ID, (news, user) => new
                {
                    Id = news.ID,
                    Username = user.Username ?? "Bilinmeyen Kullanıcı",
                    ProfilePhoto = user.ProfilePhoto,
                    Content = news.Content ?? "",
                    Photo = news.Photo,
                    PublishDate = news.PublishDate
                })
                .OrderByDescending(n => n.PublishDate)
                .Skip(skip)
                .Take(pageSize)
                .ToListAsync();

            var newsList = rawNews
                .Select(n => new NewsDto
                {
                    Id = n.Id,
                    Username = n.Username,
                    ProfilePhoto = n.ProfilePhoto,
                    Content = n.Content,
                    Photo = n.Photo,
                    TimeAgo = GetTimeAgo(n.PublishDate),
                    likeCount = _context.UserNewsLike.Count(l => l.NewsID == n.Id),
                    commentCount = _context.UserNewsComment.Count(c => c.NewsID == n.Id),
                    isLiked = false,
                    isSaved = false
                })
                .ToList();

            await SetUserInteractions(newsList, currentUserId);

            return Ok(newsList);
        }

        [Authorize]
        [HttpPost("{newsId}/like")]
        public async Task<IActionResult> ToggleLike(int newsId)
        {
            var currentUserId = GetCurrentUserId();
            if (!currentUserId.HasValue)
                return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

            var existing = await _context.UserNewsLike
                .FirstOrDefaultAsync(l => l.NewsID == newsId && l.UserID == currentUserId.Value);

            if (existing != null)
                _context.UserNewsLike.Remove(existing);
            else
                _context.UserNewsLike.Add(new UserNewsLike { NewsID = newsId, UserID = currentUserId.Value });

            await _context.SaveChangesAsync();
            return Ok(new { success = true });
        }

        [Authorize]
        [HttpPost("{newsId}/save")]
        public async Task<IActionResult> ToggleSave(int newsId)
        {
            var currentUserId = GetCurrentUserId();
            if (!currentUserId.HasValue)
                return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

            var existing = await _context.UserNewsSave
                .FirstOrDefaultAsync(s => s.NewsID == newsId && s.UserID == currentUserId.Value);

            if (existing != null)
                _context.UserNewsSave.Remove(existing);
            else
                _context.UserNewsSave.Add(new UserNewsSave { NewsID = newsId, UserID = currentUserId.Value });

            await _context.SaveChangesAsync();
            return Ok(new { success = true });
        }

        private async Task SetUserInteractions(List<NewsDto> newsList, int? currentUserId)
        {
            if (!currentUserId.HasValue || !newsList.Any()) return;

            var newsIds = newsList.Select(n => n.Id).ToList();

            var likedNewsIds = await _context.UserNewsLike
                .Where(l => l.UserID == currentUserId.Value && newsIds.Contains(l.NewsID))
                .Select(l => l.NewsID)
                .ToListAsync();

            var savedNewsIds = await _context.UserNewsSave
                .Where(s => s.UserID == currentUserId.Value && newsIds.Contains(s.NewsID))
                .Select(s => s.NewsID)
                .ToListAsync();

            foreach (var news in newsList)
            {
                news.isLiked = likedNewsIds.Contains(news.Id);
                news.isSaved = savedNewsIds.Contains(news.Id);
            }
        }

        private string GetTimeAgo(DateTime dateTime)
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
}
