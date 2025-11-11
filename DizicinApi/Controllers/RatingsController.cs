using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models.Dtos;

namespace SeriesAppApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class RatingsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public RatingsController(AppDbContext context)
        {
            _context = context;
        }

        // 1️⃣ Belirli bir diziye ait reytingler
        [HttpGet("series/{seriesId}")]
        public async Task<ActionResult<IEnumerable<SeriesRatingDto>>> GetRatingsBySeries(int seriesId)
        {
            var ratings = await _context.SeriesRating
                .Where(r => r.SeriesID == seriesId)
                .OrderBy(r => r.SeasonNumber)
                .ThenBy(r => r.EpisodeNumber)
                .Select(r => new SeriesRatingDto
                {
                    SeasonNumber = r.SeasonNumber,
                    EpisodeNumber = r.EpisodeNumber,
                    Total = r.Total.HasValue ? r.Total.Value.ToString("0.00") : null,
                    Ab = r.Ab.HasValue ? r.Ab.Value.ToString("0.00") : null,
                    Abc1 = r.Abc1.HasValue ? r.Abc1.Value.ToString("0.00") : null
                })
                .ToListAsync();

            return Ok(ratings);
        }

        // 2️⃣ Belirli bir tarihteki tüm dizilerin reytingleri
        [HttpGet("date/{date}")]
        public async Task<ActionResult<IEnumerable<SeriesRatingDto>>> GetRatingsByDate(DateTime date)
        {
            var ratings = await _context.SeriesRating
                .Join(_context.Series,
                    rating => rating.SeriesID,
                    series => series.ID,
                    (rating, series) => new { rating, series })
                .Where(x => x.series.StartDate.Date <= date.Date &&
                            (x.series.EndDate == null || x.series.EndDate.Value.Date >= date.Date))
                .OrderBy(x => x.series.Title)
                .ThenBy(x => x.rating.SeasonNumber)
                .ThenBy(x => x.rating.EpisodeNumber)
                .Select(x => new SeriesRatingDto
                {
                    SeriesTitle = x.series.Title,
                    SeasonNumber = x.rating.SeasonNumber,
                    EpisodeNumber = x.rating.EpisodeNumber,
                    Total = x.rating.Total.HasValue ? x.rating.Total.Value.ToString("0.00") : null,
                    Ab = x.rating.Ab.HasValue ? x.rating.Ab.Value.ToString("0.00") : null,
                    Abc1 = x.rating.Abc1.HasValue ? x.rating.Abc1.Value.ToString("0.00") : null,
                    SeasonCount = x.series.SeasonCount,
                    EpisodeCount = x.series.EpisodeCount
                })
                .ToListAsync();

            return Ok(ratings);
        }
    }
}