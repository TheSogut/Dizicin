using SeriesAppApi.Models;

public class UserPostComment
{
    public int ID { get; set; }
    public int UserID { get; set; }
    public int PostID { get; set; }
    public string? Message { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation property (isteğe bağlı)
    public User? User { get; set; }
}