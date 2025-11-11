using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.DTOs;

namespace SeriesAppApi.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class GenreContentController : ControllerBase
    {
        private readonly AppDbContext _context;

        public GenreContentController(AppDbContext context)
        {
            _context = context;
        }

        [HttpGet("series")]
        public async Task<ActionResult<IEnumerable<GenreContentDto>>> GetSeriesByGenre([FromQuery] string? genre)
        {
            var query = _context.Genre.AsQueryable();

            if (!string.IsNullOrEmpty(genre))
                query = query.Where(g => g.Name == genre);

            var genres = await query.ToListAsync();
            var result = new List<GenreContentDto>();

            foreach (var g in genres)
            {
                var seriesList = await _context.SeriesGenre
                    .Where(sg => sg.GenreID == g.ID)
                    .Select(sg => sg.Series)
                    .Take(string.IsNullOrEmpty(genre) ? 10 : int.MaxValue)
                    .Select(s => new ContentItemDto
                    {
                        Id = s.ID,
                        Title = s.Title,
                        Poster = s.Poster,
                        Type = "Dizi",
                        StartDate = s.StartDate,
                        EndDate = s.EndDate
                    })
                    .ToListAsync();

                result.Add(new GenreContentDto
                {
                    Genre = g.Name,
                    Items = seriesList.Cast<ContentItemDto>().ToList()
                });
            }

            return Ok(result);
        }

        [HttpGet("movies")]
        public async Task<ActionResult<IEnumerable<GenreContentDto>>> GetMoviesByGenre([FromQuery] string? genre)
        {
            var query = _context.Genre.AsQueryable();

            if (!string.IsNullOrEmpty(genre))
                query = query.Where(g => g.Name == genre);

            var genres = await query.ToListAsync();
            var result = new List<GenreContentDto>();

            foreach (var g in genres)
            {
                var movieIds = await _context.MovieGenre
                    .Where(mg => mg.GenreID == g.ID)
                    .Select(mg => mg.MovieId)
                    .ToListAsync();

                var movieList = await _context.Movie
                    .Where(m => movieIds.Contains(m.ID))
                    .OrderByDescending(m => m.ID)
                    .Take(string.IsNullOrEmpty(genre) ? 10 : int.MaxValue)
                    .Select(m => new ContentItemDto
                    {
                        Id = m.ID,
                        Title = m.Title,
                        Poster = m.Poster,
                        Type = "Film",
                        ReleaseDate = m.ReleaseDate
                    })
                    .ToListAsync();

                result.Add(new GenreContentDto
                {
                    Genre = g.Name,
                    Items = movieList.Cast<ContentItemDto>().ToList()
                });
            }

            return Ok(result);
        }
    }
}
