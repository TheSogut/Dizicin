using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;
using System.Security.Claims;
using System.Text.Json;

[ApiController]
[Route("api/[controller]")]
[Authorize] 
public class SeriesController : ControllerBase
{
    private readonly AppDbContext _context;

    public SeriesController(AppDbContext context)
    {
        _context = context;
    }

    // Kullanışlı helper
    private int? GetUserId()
    {
        var id =
            User.FindFirstValue(ClaimTypes.NameIdentifier) ??
            User.FindFirst("id")?.Value ??
            User.FindFirst("sub")?.Value;

        if (int.TryParse(id, out var uid)) return uid;
        return null;
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<SeriesDetailDto>> GetSeriesDetail(int id)
    {
        var series = await _context.Series.FindAsync(id);
        if (series == null) return NotFound();

        var dto = new SeriesDetailDto
        {
            ID = series.ID,
            Title = series.Title,
            CoverPhoto = series.CoverPhoto,
            Poster = series.Poster,
            Description = series.Description,
            Channel = series.Channel,
            SeasonCount = series.SeasonCount,
            EpisodeCount = series.EpisodeCount,
            ReleaseInfo = series.EndDate.HasValue
                ? $"{series.StartDate.Year} - {series.EndDate.Value.Year}"
                : $"{series.StartDate.Year} - Devam Ediyor",
            ImdbID = series.ImdbID,
        };

        return Ok(dto);
    }

    [HttpGet("{seriesId}/watch-status")]
    public async Task<IActionResult> GetWatchStatus(int seriesId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var userSeries = await _context.UserSeries
            .Include(us => us.WatchStatus)
            .FirstOrDefaultAsync(us => us.UserID == userId && us.SeriesID == seriesId);

        if (userSeries == null)
            return Ok(null); // "null" döner; Flutter tarafı bunu zaten handle ediyor

        return Ok(new { statusName = userSeries.WatchStatus?.StatusName });
    }

    [HttpPost("{seriesId}/watch-status")]
    public async Task<IActionResult> UpdateWatchStatus(int seriesId, [FromBody] UpdateWatchStatusDto dto)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        // ID ile direkt bul
        var status = await _context.WatchStatus.FindAsync(dto.StatusId);
        if (status == null)
            return BadRequest("Geçersiz durum ID'si.");

        var userSeries = await _context.UserSeries
            .FirstOrDefaultAsync(us => us.UserID == userId && us.SeriesID == seriesId);

        if (userSeries == null)
        {
            userSeries = new UserSeries
            {
                UserID = userId.Value,
                SeriesID = seriesId,
                WatchStatusID = status.ID
            };
            _context.UserSeries.Add(userSeries);
        }
        else
        {
            userSeries.WatchStatusID = status.ID;
            _context.UserSeries.Update(userSeries);
        }

        await _context.SaveChangesAsync();
        return Ok(new { message = "İzleme durumu güncellendi" });
    }
    [HttpPost("{seriesId}/rate")]
    public async Task<IActionResult> RateSeries(int seriesId, [FromBody] RateDto dto)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        if (dto.Rating < 1 || dto.Rating > 10)
            return BadRequest("Puan 1 ile 10 arasında olmalı.");

        var existing = await _context.SerieRating
            .FirstOrDefaultAsync(r => r.SerieID == seriesId && r.UserID == userId);

        if (existing != null)
            existing.Rating = dto.Rating;
        else
            _context.SerieRating.Add(new SerieRating
            {
                SerieID = seriesId,
                UserID = userId.Value,
                Rating = dto.Rating
            });

        await _context.SaveChangesAsync();
        return Ok();
    }
    [HttpGet("{serieId}/rating-summary")]
    public async Task<IActionResult> GetSeriesRatingSummary(int serieId)
    {
        var ratings = await _context.SerieRating
            .Where(r => r.SerieID == serieId)
            .ToListAsync();

        if (!ratings.Any())
            return Ok(new { average = 0, totalVotes = 0 });

        var average = ratings.Average(r => r.Rating);
        var totalVotes = ratings.Count;

        return Ok(new { average, totalVotes });
    }
    [HttpGet("{seriesId}/my-rating")]
    public async Task<IActionResult> GetMySeriesRating(int seriesId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var rating = await _context.SerieRating
            .Where(r => r.SerieID == seriesId && r.UserID == userId)
            .Select(r => (int?)r.Rating) // 🔹 nullable döndür
            .FirstOrDefaultAsync();

        if (rating == null)
            return Ok(null); // hiç oy vermemiş

        return Ok(rating.Value); // kullanıcı puanı döner
    }
    [HttpGet("{id}/game-detail")]
    public async Task<ActionResult<SeriesGameDetailDto>> GetSeriesGameDetail(int id)
    {
        var series = await _context.Series
            .Include(s => s.SeriesChannels)
                .ThenInclude(sc => sc.Channel)
            .Include(s => s.SeriesProductionCompanies)
                .ThenInclude(spc => spc.ProductionCompany)
            .FirstOrDefaultAsync(s => s.ID == id);

        if (series == null)
            return NotFound();

        var channel = series.SeriesChannels.FirstOrDefault()?.Channel;
        var productionCompany = series.SeriesProductionCompanies.FirstOrDefault()?.ProductionCompany;

        var dto = new SeriesGameDetailDto
        {
            ID = series.ID,
            Title = series.Title,
            Poster = series.Poster,
            CoverPhoto = series.CoverPhoto,
            ChannelName = channel?.ChannelName,
            ChannelLogo = channel?.ProfilePhoto,
            StartYear = series.StartDate.Year,
            SeasonCount = series.SeasonCount,
            ProductionCompanyName = productionCompany?.CompanyName,
            ProductionCompanyLogo = productionCompany?.ProfilePhoto,
            ImdbID = series.ImdbID,
            ImdbRating = await GetImdbRatingFromApi(series.ImdbID)
        };

        return Ok(dto);
    }
    private async Task<double?> GetImdbRatingFromApi(string? imdbId)
    {
        if (string.IsNullOrWhiteSpace(imdbId))
            return null;

        using var client = new HttpClient();
        var url = $"https://api.imdbapi.dev/titles/{imdbId}";
        var response = await client.GetAsync(url);

        if (!response.IsSuccessStatusCode)
            return null;

        var json = await response.Content.ReadFromJsonAsync<Dictionary<string, object>>();
        if (json != null && json.TryGetValue("rating", out var ratingObj))
        {
            var ratingDict = ratingObj as JsonElement?;
            if (ratingDict.HasValue && ratingDict.Value.TryGetProperty("aggregateRating", out var agg))
            {
                if (agg.TryGetDouble(out var rating))
                    return rating;
            }
        }

        return null;
    }
}
public class RateDto
{
    public int Rating { get; set; }
}

public class UpdateWatchStatusDto
{
    public int StatusId { get; set; }
}