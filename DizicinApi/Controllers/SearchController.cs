using Microsoft.AspNetCore.Mvc;
using SeriesAppApi.Models;
using SeriesAppApi.DTOs;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;

namespace SeriesAppApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class SearchController : ControllerBase
    {
        private readonly AppDbContext _context;

        public SearchController(AppDbContext context)
        {
            _context = context;
        }

        // Genel arama (kullanıcı + dizi + film)
        [HttpGet]
        public async Task<ActionResult<IEnumerable<SearchResultDto>>> Search(string q)
        {
            if (string.IsNullOrWhiteSpace(q))
                return Ok(new List<SearchResultDto>());

            q = q.ToLower();

            var users = await _context.User
                .Where(u => u.Username.ToLower().Contains(q))
                .Select(u => new SearchResultDto
                {
                    Id = u.ID,
                    Title = u.Username,
                    Type = "Kullanıcı",
                    Image = u.ProfilePhoto
                }).ToListAsync();

            var series = await _context.Series
                .Where(s => s.Title.ToLower().Contains(q))
                .Select(s => new SearchResultDto
                {
                    Id = s.ID,
                    Title = s.Title,
                    Type = "Dizi",
                    Image = s.Poster
                }).ToListAsync();

            var movies = await _context.Movie
                .Where(m => m.Title.ToLower().Contains(q))
                .Select(m => new SearchResultDto
                {
                    Id = m.ID,
                    Title = m.Title,
                    Type = "Film",
                    Image = m.Poster
                }).ToListAsync();

            var results = users.Concat(series).Concat(movies).ToList();
            return Ok(results);
        }

        // Sadece diziler
        [HttpGet("series")]
        public async Task<ActionResult<IEnumerable<SearchResultDto>>> SearchSeries(string q)
        {
            if (string.IsNullOrWhiteSpace(q))
                return Ok(new List<SearchResultDto>());

            q = q.ToLower();

            var series = await _context.Series
                .Where(s => s.Title.ToLower().Contains(q))
                .Select(s => new SearchResultDto
                {
                    Id = s.ID,
                    Title = s.Title,
                    Type = "Dizi",
                    Image = s.Poster
                }).ToListAsync();

            return Ok(series);
        }

        // Sadece filmler
        [HttpGet("movies")]
        public async Task<ActionResult<IEnumerable<SearchResultDto>>> SearchMovies(string q)
        {
            if (string.IsNullOrWhiteSpace(q))
                return Ok(new List<SearchResultDto>());

            q = q.ToLower();

            var movies = await _context.Movie
                .Where(m => m.Title.ToLower().Contains(q))
                .Select(m => new SearchResultDto
                {
                    Id = m.ID,
                    Title = m.Title,
                    Type = "Film",
                    Image = m.Poster
                }).ToListAsync();

            return Ok(movies);
        }

        // Rastgele dizi
        [HttpGet("random-id")]
        public async Task<ActionResult<int>> GetRandomSeriesId()
        {
            var count = await _context.Series.CountAsync();
            if (count == 0) return NotFound("Hiç dizi yok.");

            var random = new Random();
            var skip = random.Next(0, count);

            var seriesId = await _context.Series
                .OrderBy(s => s.ID) // sıralama garanti olsun
                .Skip(skip)
                .Select(s => s.ID)
                .FirstOrDefaultAsync();

            return Ok(seriesId);
        }
    }
}
