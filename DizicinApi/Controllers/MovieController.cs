using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/[controller]")]
public class MovieController : ControllerBase
{
    private readonly AppDbContext _context;

    public MovieController(AppDbContext context)
    {
        _context = context;
    }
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
    public async Task<ActionResult<MovieDetailDto>> GetMoviesDetail(int id)
    {
        var movie = await _context.Movie.FindAsync(id);
        if (movie == null) return NotFound();

        var dto = new MovieDetailDto
        {
            ID = movie.ID,
            Title = movie.Title,
            CoverPhoto = movie.CoverPhoto,
            Poster = movie.Poster,
            Description = movie.Description,
            ReleaseInfo = movie.ReleaseDate.Year.ToString(),
            ImdbID = movie.ImdbID,
        };

        return Ok(dto);
    }
    [HttpGet("{movieId}/watch-status")]
    public async Task<IActionResult> GetWatchStatus(int movieId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var userMovies = await _context.UserMovie
            .Include(us => us.WatchStatus)
            .FirstOrDefaultAsync(us => us.UserID == userId && us.MovieID == movieId);

        if (userMovies == null)
            return Ok(null); // "null" döner; Flutter tarafı bunu zaten handle ediyor

        return Ok(new { statusName = userMovies.WatchStatus?.StatusName });
    }

    [HttpPost("{movieId}/watch-status")]
    public async Task<IActionResult> UpdateWatchStatus(int movieId, [FromBody] UpdateWatchStatusDto dto)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        // ID ile direkt bul
        var status = await _context.WatchStatus.FindAsync(dto.StatusId);
        if (status == null)
            return BadRequest("Geçersiz durum ID'si.");

        var userMovies = await _context.UserMovie
            .FirstOrDefaultAsync(us => us.UserID == userId && us.MovieID == movieId);

        if (userMovies == null)
        {
            userMovies = new UserMovie
            {
                UserID = userId.Value,
                MovieID = movieId,
                WatchStatusID = status.ID
            };
            _context.UserMovie.Add(userMovies);
        }
        else
        {
            userMovies.WatchStatusID = status.ID;
            _context.UserMovie.Update(userMovies);
        }

        await _context.SaveChangesAsync();
        return Ok(new { message = "İzleme durumu güncellendi" });
    }
    [HttpPost("{movieId}/rate")]
    public async Task<IActionResult> RateSeries(int movieId, [FromBody] RateDto dto)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        if (dto.Rating < 1 || dto.Rating > 10)
            return BadRequest("Puan 1 ile 10 arasında olmalı.");

        var existing = await _context.MovieRating
            .FirstOrDefaultAsync(r => r.MovieID == movieId && r.UserID == userId);

        if (existing != null)
            existing.Rating = dto.Rating;
        else
            _context.MovieRating.Add(new MovieRating
            {
                MovieID = movieId,
                UserID = userId.Value,
                Rating = dto.Rating
            });

        await _context.SaveChangesAsync();
        return Ok();
    }
    [HttpGet("{movieId}/rating-summary")]
    public async Task<IActionResult> GetMovieRatingSummary(int movieId)
    {
        var ratings = await _context.MovieRating
            .Where(r => r.MovieID == movieId)
            .ToListAsync();

        if (!ratings.Any())
            return Ok(new { average = 0, totalVotes = 0 });

        var average = ratings.Average(r => r.Rating);
        var totalVotes = ratings.Count;

        return Ok(new { average, totalVotes });
    }
    [HttpGet("{movieId}/my-rating")]
    public async Task<IActionResult> GetMyMovieRating(int movieId)
    {
        var userId = GetUserId();
        if (userId is null) return Unauthorized();

        var rating = await _context.MovieRating
            .Where(r => r.MovieID == movieId && r.UserID == userId)
            .Select(r => (int?)r.Rating) // 🔹 nullable döndür
            .FirstOrDefaultAsync();

        if (rating == null)
            return Ok(null); // hiç oy vermemiş

        return Ok(rating.Value); // kullanıcı puanı döner
    }
}
