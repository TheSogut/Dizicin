using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/genre")]
public class GenreController : ControllerBase
{
    private readonly AppDbContext _context;

    public GenreController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("series/{seriesId}")]
    public async Task<ActionResult<IEnumerable<GenreDto>>> GetGenresBySeries(int seriesId)
    {
        var genres = await _context.SeriesGenre
            .Where(sg => sg.SeriesID == seriesId)
            .Join(_context.Genre,
                sg => sg.GenreID,
                g => g.ID,
                (sg, g) => new GenreDto
                {
                    Id = g.ID,
                    Name = g.Name
                })
            .ToListAsync();

        return Ok(genres);
    }
    [HttpGet("movie/{movieId}")]
    public async Task<ActionResult<IEnumerable<GenreDto>>> GetGenresByMovie(int movieId)
    {
        var genres = await _context.MovieGenre
            .Where(sg => sg.MovieId == movieId)
            .Join(_context.Genre,
                sg => sg.GenreID,
                g => g.ID,
                (sg, g) => new GenreDto
                {
                    Id = g.ID,
                    Name = g.Name
                })
            .ToListAsync();

        return Ok(genres);
    }
}
