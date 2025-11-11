public class PostDto
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public int SeriesId { get; set; }
    public DateTime PostDate { get; set; }
    public string? RelativeTime { get; set; }
    public string? Content { get; set; }

    public string? Username { get; set; }
    public string? UserProfilePhoto { get; set; }

    public string? SeriesTitle { get; set; }
    public string? SeriesPoster { get; set; }
    public string? SeriesCover { get; set; }
    public string? Channel { get; set; }
    public int? postCount { get; set; }
    public int likeCount { get; set; }
    public int commentCount { get; set; }
    public bool isLiked { get; set; }
    public bool isSaved { get; set; }
}
