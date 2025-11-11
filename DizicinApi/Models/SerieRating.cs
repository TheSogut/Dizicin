using SeriesAppApi.Models;

public class SerieRating
{
    public int ID { get; set; }

    public int SerieID { get; set; }
    public Series Serie { get; set; } = null!;

    public int UserID { get; set; }
    public User User { get; set; } = null!;

    public int Rating { get; set; } // 1-10 arası

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}