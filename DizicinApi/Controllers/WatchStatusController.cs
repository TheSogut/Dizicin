using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

namespace SeriesAppApi.Controllers
{
    [ApiController]
    [Route("api/watchstatus")]
    public class WatchStatusController : ControllerBase
    {
        private readonly AppDbContext _context;

        public WatchStatusController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet("series")]
        public async Task<IActionResult> GetUserSeriesByStatus(int userId, int statusId)
        {
            var series = await _context.UserSeries
                .Include(us => us.Series)
                .Include(us => us.WatchStatus)
                .Where(us => us.UserID == userId && us.WatchStatus!.ID == statusId)
                .Select(us => new
                {
                    id = us.Series!.ID,
                    title = us.Series.Title,
                    startDate = us.Series.StartDate.Year.ToString(),
                    endDate = us.Series.EndDate.HasValue ? us.Series.EndDate.Value.Year.ToString() : null,
                    description = us.Series.Description,
                    poster = us.Series.Poster
                })
                .ToListAsync();

            return Ok(series);
        }

        [HttpGet("movies")]
        public async Task<IActionResult> GetUserMoviesByStatus(int userId, int statusId)
        {
            var movies = await _context.UserMovie
                .Include(um => um.Movie)
                .Include(um => um.WatchStatus)
                .Where(um => um.UserID == userId && um.WatchStatus!.ID == statusId)
                .Select(um => new
                {
                    id = um.Movie!.ID,
                    title = um.Movie.Title,
                    releaseDate = um.Movie.ReleaseDate.Year.ToString(),
                    description = um.Movie.Description,
                    poster = um.Movie.Poster
                })
                .ToListAsync();

            return Ok(movies);
        }
    }
}
