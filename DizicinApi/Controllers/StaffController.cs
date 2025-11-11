using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/[controller]")]
public class StaffController : ControllerBase
{
    private readonly AppDbContext _context;

    public StaffController(AppDbContext context)
    {
        _context = context;
    }

    // GET: api/series/{seriesId}/staff
    [HttpGet("~/api/series/{seriesId}/staff")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetStaffBySeries(int seriesId)
    {
        var staffList = await _context.SeriesStaff
            .Where(ss => ss.SeriesID == seriesId)
            .Join(_context.Staff,               // Staff tablosuna join
                ss => ss.StaffID,               // SeriesStaff.StaffID
                s => s.ID,                      // Staff.ID
                (ss, s) => new PersonDto
                {
                    Id = s.ID,
                    Name = s.FirstName + " " + s.LastName,
                    Role = ss.Role ?? "Ekip", // Öncelik SeriesStaff.Role
                    Image = s.ProfilePhoto
                })
            .ToListAsync();

        return Ok(staffList);
    }
    [HttpGet("~/api/movies/{movieId}/staff")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetStaffByMovie(int movieId)
    {
        var staffList = await _context.MovieStaff
            .Where(ss => ss.MovieID == movieId)
            .Join(_context.Staff,               // Staff tablosuna join
                ss => ss.StaffID,               // SeriesStaff.StaffID
                s => s.ID,                      // Staff.ID
                (ss, s) => new PersonDto
                {
                    Id = s.ID,
                    Name = s.FirstName + " " + s.LastName,
                    Role = ss.Role ?? "Ekip", // Öncelik SeriesStaff.Role
                    Image = s.ProfilePhoto
                })
            .ToListAsync();

        return Ok(staffList);
    }
    [HttpGet("{staffId}")]
    public async Task<ActionResult<ActorDetailDto>> GetStaffDetail(int staffId)
    {
        var staff = await _context.Staff.FindAsync(staffId);
        if (staff == null) return NotFound();

        var dto = new ActorDetailDto
        {
            ActorId = staff.ID,
            FullName = staff.FirstName + " " + staff.LastName,
            BirthDate = staff.BirthDate,
            Age = staff.BirthDate.HasValue
                ? DateTime.Now.Year - staff.BirthDate.Value.Year -
                  (DateTime.Now.DayOfYear < staff.BirthDate.Value.DayOfYear ? 1 : 0)
                : 0,
            ProfilePhoto = staff.ProfilePhoto,
            CoverPhoto = staff.CoverPhoto,
            Biography = staff.Biography,
            SeriesCount = await _context.SeriesStaff.CountAsync(s => s.StaffID == staff.ID),
            MovieCount = await _context.MovieStaff.CountAsync(m => m.StaffID == staff.ID),

            Series = await _context.SeriesStaff
                .Where(s => s.StaffID == staff.ID)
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

            Movies = await _context.MovieStaff
                .Where(m => m.StaffID == staff.ID)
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

            Awards = await _context.StaffAward
                .Where(a => a.StaffID == staff.ID)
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
    [HttpGet("{staffId}/series")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetSeriesByStaff(int staffId)
    {
        var series = await _context.SeriesStaff
            .Where(sa => sa.StaffID == staffId)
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
    [HttpGet("{staffId}/movies")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetMoviesByStaff(int staffId)
    {
        var series = await _context.MovieStaff
            .Where(sa => sa.StaffID == staffId)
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
