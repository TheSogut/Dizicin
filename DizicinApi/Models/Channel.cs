namespace SeriesAppApi.Models
{
    public class Channel
    {
        public int ID { get; set; }
        public string ChannelName { get; set; } = null!;
        public DateTime? FoundationDate { get; set; }
        public string? Period { get; set; }
        public string? ProfilePhoto { get; set; }
        public string? CoverPhoto { get; set; }
        public string? AboutChannel { get; set; }

    }
}