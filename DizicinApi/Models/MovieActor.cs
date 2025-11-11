namespace SeriesAppApi.Models
{
    public class MovieActor
    {
        public int ID { get; set; }
        public int ActorID { get; set; }
        public int MovieID { get; set; }
        public string? Role { get; set; }
    }
}