namespace SeriesAppApi.Models
{
    public class SeriesActor
    {
        public int ID { get; set; }
        public int ActorID { get; set; }
        public int SeriesID { get; set; }
        public string? Role { get; set; }
    }
}