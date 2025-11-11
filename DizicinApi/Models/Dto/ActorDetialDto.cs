using SeriesAppApi.Models.Dto;

public class ActorDetailDto
{
    public int ActorId { get; set; }
    public string FullName { get; set; } = null!;
    public DateTime? BirthDate { get; set; }
    public int Age { get; set; }
    public string? ProfilePhoto { get; set; }
    public string? CoverPhoto { get; set; }
    public string? Biography { get; set; }
    public int SeriesCount { get; set; }
    public int MovieCount { get; set; }

    public List<WorkDto> Series { get; set; } = new();
    public List<WorkDto> Movies { get; set; } = new();
    public List<AwardDto> Awards { get; set; } = new();
    public List<NewsDto> News { get; set; } = new();
}

public class WorkDto
{
    public int Id { get; set; }
    public string Title { get; set; } = null!;
    public string? Poster { get; set; }
    public int Year { get; set; }
}
