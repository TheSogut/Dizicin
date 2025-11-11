public class MovieDetailDto
{
    public int ID { get; set; }
    public string? Title { get; set; }
    public string? CoverPhoto { get; set; }
    public string? Poster { get; set; }
    public string? Description { get; set; }
    public string? ReleaseInfo { get; set; } // "2006 - Devam Ediyor" gibi
    public string? ImdbID { get; set; }
}
