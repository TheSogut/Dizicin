public class FeedDto
{
    public int Id { get; set; }
    public string Type { get; set; } = null!; 
    public int UserId { get; set; }
    public string Username { get; set; } = null!;
    public string? UserProfilePhoto { get; set; }

    public string? Content { get; set; }
    public DateTime PostDate { get; set; }
    public string? RelativeTime { get; set; }

    // Dizi/film özel alanları
    public int? SeriesId { get; set; }
    public string? SeriesTitle { get; set; }
    public string? SeriesPoster { get; set; }
    public string? SeriesCover { get; set; }
    public string? Channel { get; set; }
    public int? PostCount { get; set; }

    // Haber özel alanları
    public string? Photo { get; set; }

    // Etkileşimler
    public int LikeCount { get; set; }
    public int CommentCount { get; set; }
    public bool IsLiked { get; set; }
    public bool IsSaved { get; set; }
}
