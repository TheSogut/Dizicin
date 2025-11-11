namespace SeriesAppApi.Models
{
    public class ActorAward
    {
        public int ID { get; set; }
        public int ActorID { get; set; }
        public string AwardName { get; set; } = null!;
        public int? Year { get; set; }
    }
}