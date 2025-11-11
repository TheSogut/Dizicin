namespace SeriesAppApi.Models.Dtos
{
    public class SeriesRatingDto
    {
        public string? SeriesTitle { get; set; } // Tarihe göre çağrıldığında dolacak
        public int? SeasonNumber { get; set; }
        public int? EpisodeNumber { get; set; }
        public string? Total { get; set; }
        public string? Ab { get; set; }
        public string? Abc1 { get; set; }
        public int? SeasonCount { get; set; } // Tarihe göre çağrıldığında dolacak
        public int? EpisodeCount { get; set; } // Tarihe göre çağrıldığında dolacak
    }
}