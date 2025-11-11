namespace SeriesAppApi.Models.Dto
{
    public class NewsDto
    {
        public int Id { get; set; }
        public string Username { get; set; } = null!;
        public string? ProfilePhoto { get; set; }
        public string? Content { get; set; }
        public string? Photo { get; set; }
        public string TimeAgo { get; set; } = null!;

        public int likeCount { get; set; }
        public int commentCount { get; set; }
        public bool isLiked { get; set; }
        public bool isSaved { get; set; }
    }
}
