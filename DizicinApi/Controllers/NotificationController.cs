using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;

[ApiController]
[Route("api")]
public class NotificationController : ControllerBase
{
    private readonly AppDbContext _context;

    public NotificationController(AppDbContext context)
    {
        _context = context;
    }
    private int? GetUserId()
    {
        // Sık kullanılan claim anahtarları: NameIdentifier (nameid), "id", "sub"
        var id =
            User.FindFirstValue(ClaimTypes.NameIdentifier) ??
            User.FindFirst("id")?.Value ??
            User.FindFirst("sub")?.Value;

        if (int.TryParse(id, out var uid)) return uid;
        return null;
    }

    [HttpGet("series/{seriesId}/notification-status")]
    public async Task<IActionResult> GetSeriesNotificationStatus(int seriesId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var notification = await _context.UserSerieNotification
            .FirstOrDefaultAsync(n => n.UserID == userId && n.SerieID == seriesId);

        return Ok(notification?.IsNotified ?? false);
    }

    [HttpPut("series/{seriesId}/toggle-notification")]
    public async Task<IActionResult> ToggleSeriesNotification(int seriesId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var notification = await _context.UserSerieNotification
            .FirstOrDefaultAsync(n => n.UserID == userId && n.SerieID == seriesId);

        if (notification == null)
        {
            notification = new UserSeriesNotification
            {
                UserID = userId.Value,
                SerieID = seriesId,
                IsNotified = true
            };
            _context.UserSerieNotification.Add(notification);
        }
        else
        {
            notification.IsNotified = !notification.IsNotified;
            _context.UserSerieNotification.Update(notification);
        }

        await _context.SaveChangesAsync();
        return Ok(notification.IsNotified);
    }

    [HttpGet("movie/{movieId}/notification-status")]
    public async Task<IActionResult> GetMovieNotificationStatus(int movieId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var notification = await _context.UserMovieNotification
            .FirstOrDefaultAsync(n => n.UserID == userId && n.MovieID == movieId);

        return Ok(notification?.IsNotified ?? false);
    }

    [HttpPut("movie/{movieId}/toggle-notification")]
    public async Task<IActionResult> ToggleMovieNotification(int movieId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var notification = await _context.UserMovieNotification
            .FirstOrDefaultAsync(n => n.UserID == userId && n.MovieID == movieId);

        if (notification == null)
        {
            notification = new UserMovieNotification
            {
                UserID = userId.Value,
                MovieID = movieId,
                IsNotified = true
            };
            _context.UserMovieNotification.Add(notification);
        }
        else
        {
            notification.IsNotified = !notification.IsNotified;
            _context.UserMovieNotification.Update(notification);
        }

        await _context.SaveChangesAsync();
        return Ok(notification.IsNotified);
    }

    // 🧑 ACTOR
    [HttpGet("actor/{actorId}/notification-status")]
    public async Task<IActionResult> GetActorNotificationStatus(int actorId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var notification = await _context.UserActorNotification
            .FirstOrDefaultAsync(n => n.UserID == userId && n.ActorID == actorId);

        return Ok(notification?.IsNotified ?? false);
    }

    [HttpPut("actor/{actorId}/toggle-notification")]
    public async Task<IActionResult> ToggleActorNotification(int actorId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var notification = await _context.UserActorNotification
            .FirstOrDefaultAsync(n => n.UserID == userId && n.ActorID == actorId);

        if (notification == null)
        {
            notification = new UserActorNotification
            {
                UserID = userId.Value,
                ActorID = actorId,
                IsNotified = true
            };
            _context.UserActorNotification.Add(notification);
        }
        else
        {
            notification.IsNotified = !notification.IsNotified;
            _context.UserActorNotification.Update(notification);
        }

        await _context.SaveChangesAsync();
        return Ok(notification.IsNotified);
    }
}