namespace SeriesAppApi.Models
{
    public class MovieAwards
    {
        public int ID { get; set; }
        public int MovieId { get; set; }
        public string AwardName { get; set; } = null!;
        public int? Year { get; set; }
    }
}