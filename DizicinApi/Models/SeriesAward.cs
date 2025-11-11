namespace SeriesAppApi.Models
{
    public class SeriesAward
    {
        public int ID { get; set; }
        public int SeriesID { get; set; }
        public string AwardName { get; set; } = null!;
        public int? Year { get; set; }
    }
}