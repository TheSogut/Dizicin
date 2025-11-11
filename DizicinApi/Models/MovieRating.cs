using SeriesAppApi.Models;

public class MovieRating
{
    public int ID { get; set; }

    public int MovieID { get; set; }
    public Movie Movie { get; set; } = null!;

    public int UserID { get; set; }
    public User User { get; set; } = null!;

    public int Rating { get; set; } // 1-10 arası

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}