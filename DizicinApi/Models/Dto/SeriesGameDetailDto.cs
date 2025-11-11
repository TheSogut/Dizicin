public class SeriesGameDetailDto
{
    public int ID { get; set; }
    public string Title { get; set; } = null!;
    public string? Poster { get; set; }
    public string? CoverPhoto { get; set; }
    public string? ChannelName { get; set; }
    public string? ChannelLogo { get; set; }
    public int StartYear { get; set; }
    public int? SeasonCount { get; set; }
    public string? ProductionCompanyName { get; set; }
    public string? ProductionCompanyLogo { get; set; }
    public string? ImdbID { get; set; }
    public double? ImdbRating { get; set; }
}