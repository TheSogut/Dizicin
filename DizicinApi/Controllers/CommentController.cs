using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/comments")]
public class CommentController : ControllerBase
{
    private readonly AppDbContext _context;

    public CommentController(AppDbContext context)
    {
        _context = context;
    }

    private int? GetUserId()
    {
        var id = User.FindFirstValue(ClaimTypes.NameIdentifier);
        return int.TryParse(id, out var uid) ? uid : null;
    }

    [Authorize]
    [HttpGet("post/{postId}")]
    public async Task<IActionResult> GetComments(int postId)
    {
        Console.WriteLine($"Yorumlar isteniyor: PostID = {postId}");

        var comments = await _context.UserPostComments
            .Where(c => c.PostID == postId)
            .Include(c => c.User)
            .OrderByDescending(c => c.CreatedAt)
            .Select(c => new
            {
                c.ID,
                c.Message,
                c.CreatedAt,
                c.UserID,
                Username = c.User != null ? c.User.Username : "Anonim",
                AvatarUrl = c.User != null ? c.User.ProfilePhoto : null
            })
            .ToListAsync();

        return Ok(comments);
    }
    [Authorize]
    [HttpGet("news/{newsId}")]
    public async Task<IActionResult> GetCommentsbyNews(int newsId)
    {
        Console.WriteLine($"Yorumlar isteniyor: PostID = {newsId}");

        var comments = await _context.UserNewsComment
            .Where(c => c.NewsID == newsId)
            .Include(c => c.User)
            .OrderByDescending(c => c.CreatedAt)
            .Select(c => new
            {
                c.ID,
                c.Message,
                c.CreatedAt,
                c.UserID,
                Username = c.User != null ? c.User.Username : "Anonim",
                AvatarUrl = c.User != null ? c.User.ProfilePhoto : null
            })
            .ToListAsync();

        return Ok(comments);
    }

    [Authorize]
    [HttpPost("post/{postId}/comment")]
    public async Task<IActionResult> AddComment(int postId, [FromBody] CommentDto dto)
    {
        var currentUserId = GetUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        if (string.IsNullOrWhiteSpace(dto.Message))
            return BadRequest(new { message = "Yorum boş olamaz." });

        _context.UserPostComment.Add(new UserPostComment
        {
            PostID = postId,
            UserID = currentUserId.Value,
            Message = dto.Message,
            CreatedAt = DateTime.Now
        });

        await _context.SaveChangesAsync();
        return Ok(new { success = true });
    }

    [Authorize]
    [HttpPost("news/{newsId}/comment")]
    public async Task<IActionResult> AddCommentbyNews(int newsId, [FromBody] CommentDto dto)
    {
        var currentUserId = GetUserId();
        if (!currentUserId.HasValue)
            return Unauthorized(new { message = "Kullanıcı kimliği bulunamadı." });

        if (string.IsNullOrWhiteSpace(dto.Message))
            return BadRequest(new { message = "Yorum boş olamaz." });

        _context.UserNewsComment.Add(new UserNewsComment
        {
            NewsID = newsId,
            UserID = currentUserId.Value,
            Message = dto.Message,
            CreatedAt = DateTime.Now
        });

        await _context.SaveChangesAsync();
        return Ok(new { success = true });
    }


    public class CommentDto
    {
        public required string Message { get; set; }
    }

}