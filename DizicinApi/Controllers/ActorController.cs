using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;

[ApiController]
[Route("api/actor")]
public class ActorsController : ControllerBase
{
    private readonly AppDbContext _context;

    public ActorsController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("series/{seriesId}/actors")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetActorsBySeries(int seriesId)
    {
        var actors = await _context.SeriesActor
            .Where(sa => sa.SeriesID == seriesId)
            .Join(_context.Actor,
                sa => sa.ActorID,
                a => a.ID,
                (sa, a) => new PersonDto
                {
                    Id = a.ID,
                    Name = a.FirstName + " " + a.LastName,
                    Role = sa.Role,
                    Image = a.ProfilePhoto
                })
            .ToListAsync();

        return Ok(actors);
    }

    [HttpGet("movie/{movieId}/actors")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetActorsByMovie(int movieId)
    {
        var actors = await _context.MovieActor
            .Where(sa => sa.MovieID == movieId)
            .Join(_context.Actor,
                sa => sa.ActorID,
                a => a.ID,
                (sa, a) => new PersonDto
                {
                    Id = a.ID,
                    Name = a.FirstName + " " + a.LastName,
                    Role = sa.Role,
                    Image = a.ProfilePhoto
                })
            .ToListAsync();

        return Ok(actors);
    }

    [HttpGet("{actorId}")]
    public async Task<ActionResult<ActorDetailDto>> GetActorDetail(int actorId)
    {
        var actor = await _context.Actor.FindAsync(actorId);
        if (actor == null) return NotFound();

        var dto = new ActorDetailDto
        {
            ActorId = actor.ID,
            FullName = actor.FirstName + " " + actor.LastName,
            BirthDate = actor.BirthDate,
            Age = actor.BirthDate.HasValue
                ? DateTime.Now.Year - actor.BirthDate.Value.Year -
                  (DateTime.Now.DayOfYear < actor.BirthDate.Value.DayOfYear ? 1 : 0)
                : 0,
            ProfilePhoto = actor.ProfilePhoto,
            CoverPhoto = actor.CoverPhoto,
            Biography = actor.Biography,
            SeriesCount = await _context.SeriesActor.CountAsync(s => s.ActorID == actor.ID),
            MovieCount = await _context.MovieActor.CountAsync(m => m.ActorID == actor.ID),

            Series = await _context.SeriesActor
                .Where(s => s.ActorID == actor.ID)
                .Join(_context.Series,
                    sa => sa.SeriesID,
                    s => s.ID,
                    (sa, s) => new WorkDto
                    {
                        Id = s.ID,
                        Title = s.Title,
                        Poster = s.Poster,
                        Year = s.StartDate.Year
                    }).ToListAsync(),

            Movies = await _context.MovieActor
                .Where(m => m.ActorID == actor.ID)
                .Join(_context.Movie,
                    ma => ma.MovieID,
                    m => m.ID,
                    (ma, m) => new WorkDto
                    {
                        Id = m.ID,
                        Title = m.Title,
                        Poster = m.Poster,
                        Year = m.ReleaseDate.Year
                    }).ToListAsync(),

            Awards = await _context.ActorAward
                .Where(a => a.ActorID == actor.ID)
                .Select(a => new AwardDto
                {
                    AwardID = a.ID,
                    AwardName = a.AwardName,
                    AwardDate = a.Year.HasValue
                        ? new DateTime(a.Year.Value, 1, 1)
                        : DateTime.MinValue
                })
                .ToListAsync()
        };
        return Ok(dto);
    }

    [HttpGet("{actorId}/series")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetSeriesByActor(int actorId)
    {
        var series = await _context.SeriesActor
            .Where(sa => sa.ActorID == actorId)
            .Join(_context.Series,
                sa => sa.SeriesID,
                a => a.ID,
                (sa, a) => new PersonDto
                {
                    Id = a.ID,
                    Name = a.Title,
                    Role = sa.Role,
                    Image = a.Poster
                })
            .ToListAsync();

        return Ok(series);
    }
    [HttpGet("{actorId}/movies")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetMoviesByActor(int actorId)
    {
        var series = await _context.MovieActor
            .Where(sa => sa.ActorID == actorId)
            .Join(_context.Movie,
                sa => sa.MovieID,
                a => a.ID,
                (sa, a) => new PersonDto
                {
                    Id = a.ID,
                    Name = a.Title,
                    Role = sa.Role,
                    Image = a.Poster
                })
            .ToListAsync();

        return Ok(series);
    }
}