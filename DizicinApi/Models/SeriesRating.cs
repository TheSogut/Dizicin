namespace SeriesAppApi.Models
{
    public class SeriesRating
    {
        public int ID { get; set; }
        public int SeriesID { get; set; }
        public int? SeasonNumber { get; set; }
        public int? EpisodeNumber { get; set; }
        public double? Total { get; set; }
        public double? Ab { get; set; }
        public double? Abc1 { get; set; }
    }
}