namespace SeriesAppApi.Models
{
    public class ChannelDetailDto
    {
        public int Id { get; set; }
        public string ChannelName { get; set; } = null!;
        public DateTime? FoundationDate { get; set; }
        public string? Period { get; set; }
        public string? ProfilePhoto { get; set; }
        public string? CoverPhoto { get; set; }
        public int SeriesCount { get; set; }
        public string? About { get; set; }
    }
}