using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

[ApiController]
[Route("api/")]
public class ChannelController : ControllerBase
{
    private readonly AppDbContext _context;

    public ChannelController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet("series/{seriesId}/channel")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetChannelBySeries(int seriesId)
    {
        var channel = await _context.Series
            .Where(s => s.ID == seriesId)
            .Join(_context.Channel,
                s => s.ID,
                c => c.ID,
                (s, c) => new PersonDto
                {
                    Id = c.ID,
                    Name = c.ChannelName,
                    Role = "Kanal",
                    Image = c.ProfilePhoto
                })
            .ToListAsync();

        return Ok(channel);
    }
    [HttpGet("series/{seriesId}/company")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetCompanyBySeries(int seriesId)
    {
        var company = await _context.Series
            .Where(s => s.ID == seriesId)
            .Join(_context.ProductionCompany,
                s => s.ID,
                c => c.ID,
                (s, c) => new PersonDto
                {
                    Id = c.ID,
                    Name = c.CompanyName,
                    Role = "Yapım Şirketi",
                    Image = c.ProfilePhoto
                })
            .ToListAsync();

        return Ok(company);
    }
    [HttpGet("movies/{movieId}/company")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetCompanyByMovie(int movieId)
    {
        var companies = await _context.MovieCompany
            .Where(mc => mc.MovieId == movieId)
            .Join(_context.ProductionCompany,
                mc => mc.CompanyID,
                pc => pc.ID,
                (mc, pc) => new
                {
                    Company = pc,
                    mc.Time
                })
            .Select(x => new PersonDto
            {
                Id = x.Company.ID,
                Name = x.Company.CompanyName,
                Role = "Yapım Şirketi",
                Image = x.Company.ProfilePhoto
            })
            .ToListAsync();

        return Ok(companies); // doğru değişken adı
    }

    // Kanal detayını getir
    [HttpGet("channel/{channelId}")]
    public async Task<ActionResult<ChannelDetailDto>> GetChannelDetail(int channelId)
    {
        var channel = await _context.Channel
            .FirstOrDefaultAsync(c => c.ID == channelId);

        if (channel == null)
            return NotFound();

        var dto = new ChannelDetailDto
        {
            Id = channel.ID,
            ChannelName = channel.ChannelName,
            FoundationDate = channel.FoundationDate,
            Period = channel.Period,
            ProfilePhoto = channel.ProfilePhoto,
            CoverPhoto = channel.CoverPhoto,
            SeriesCount = await _context.SeriesChannel.CountAsync(sc => sc.ChannelID == channel.ID),
            About = "" // Eğer Channel tablosunda About alanı yoksa boş bırakılır
        };

        return Ok(dto);
    }
    [HttpGet("channel/company/{companyId}")]
    public async Task<ActionResult<ChannelDetailDto>> GetCompanyDetail(int companyId)
    {
        var company = await _context.ProductionCompany
            .FirstOrDefaultAsync(c => c.ID == companyId);

        if (company == null)
            return NotFound();

        var dto = new ChannelDetailDto
        {
            Id = company.ID,
            ChannelName = company.CompanyName,
            FoundationDate = company.FoundationDate,
            Period = company.Period,
            ProfilePhoto = company.ProfilePhoto,
            CoverPhoto = company.CoverPhoto,
            SeriesCount = await _context.SeriesChannel.CountAsync(sc => sc.ChannelID == company.ID),
            About = company.AboutCompany
        };

        return Ok(dto);
    }

    [HttpGet("channel/{channelId}/series")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetSeriesByChannel(int channelId)
    {
        var series = await _context.SeriesChannel
            .Where(sa => sa.ChannelID == channelId)
            .Join(_context.Series,
                sa => sa.SeriesID,
                a => a.ID,
                (sa, a) => new PersonDto
                {
                    Id = a.ID,
                    Name = a.Title,
                    Role = a.StartDate.Year + "-" + a.EndDate!.Value.Year ?? "",
                    Image = a.Poster
                })
            .ToListAsync();

        return Ok(series);
    }
    [HttpGet("channel/company/{companyId}/series")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetSeriesByCompany(int companyId)
    {
        var series = await _context.SeriesProductionCompany
            .Where(sa => sa.CompanyID == companyId)
            .Join(_context.Series,
                sa => sa.SeriesID,
                a => a.ID,
                (sa, a) => new PersonDto
                {
                    Id = a.ID,
                    Name = a.Title,
                    Role = a.StartDate.Year + "-" + a.EndDate!.Value.Year ?? "",
                    Image = a.Poster
                })
            .ToListAsync();

        return Ok(series);
    }
    [HttpGet("channel/company/{companyId}/movies")]
    public async Task<ActionResult<IEnumerable<PersonDto>>> GetMoviesByCompany(int companyId)
    {
        var movies = await _context.MovieCompany
            .Where(mc => mc.CompanyID == companyId)
            .Join(_context.Movie,
                mc => mc.MovieId,
                m => m.ID,
                (mc, m) => new PersonDto
                {
                    Id = m.ID,
                    Name = m.Title,
                    Role = m.ReleaseDate != null ? m.ReleaseDate.Year.ToString() : "",
                    Image = m.Poster
                })
            .ToListAsync();

        return Ok(movies);
    }

}
