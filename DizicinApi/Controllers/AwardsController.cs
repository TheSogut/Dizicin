using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api")]
public class AwardController : ControllerBase
{
    private readonly AppDbContext _context;

    public AwardController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("series/{seriesId}/awards")]
    public async Task<ActionResult<IEnumerable<AwardDto>>> GetAwardsBySeries(int seriesId)
    {
        var awards = await _context.SeriesAward
            .Where(sa => sa.SeriesID == seriesId)
            .Select(sa => new AwardDto
            {
                AwardID = sa.ID,
                AwardName = sa.AwardName,
                AwardDate = sa.Year.HasValue
                    ? new DateTime(sa.Year.Value, 1, 1)
                    : DateTime.MinValue
            })
            .ToListAsync();

        return Ok(awards);
    }
    [HttpGet("actor/{actorId}/awards")]
    public async Task<ActionResult<IEnumerable<AwardDto>>> GetAwardsByActor(int actorId)
    {
        var awards = await _context.ActorAward
            .Where(sa => sa.ActorID == actorId)
            .Select(sa => new AwardDto
            {
                AwardID = sa.ID,
                AwardName = sa.AwardName,
                AwardDate = sa.Year.HasValue
                    ? new DateTime(sa.Year.Value, 1, 1)
                    : DateTime.MinValue
            })
            .ToListAsync();

        return Ok(awards);
    }
    [HttpGet("staff/{staffId}/awards")]
    public async Task<ActionResult<IEnumerable<AwardDto>>> GetAwardsByStaff(int staffId)
    {
        var awards = await _context.StaffAward
            .Where(sa => sa.StaffID == staffId)
            .Select(sa => new AwardDto
            {
                AwardID = sa.ID,
                AwardName = sa.AwardName,
                AwardDate = sa.Year.HasValue
                    ? new DateTime(sa.Year.Value, 1, 1)
                    : DateTime.MinValue
            })
            .ToListAsync();

        return Ok(awards);
    }
    [HttpGet("movies/{movieId}/awards")]
    public async Task<ActionResult<IEnumerable<AwardDto>>> GetAwardsByMovies(int movieId)
    {
        var awards = await _context.MovieAwards
            .Where(sa => sa.MovieId == movieId)
            .Select(sa => new AwardDto
            {
                AwardID = sa.ID,
                AwardName = sa.AwardName,
                AwardDate = sa.Year.HasValue
                    ? new DateTime(sa.Year.Value, 1, 1)
                    : DateTime.MinValue
            })
            .ToListAsync();

        return Ok(awards);
    }
}
