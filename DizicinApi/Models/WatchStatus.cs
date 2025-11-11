namespace SeriesAppApi.Models
{
    public class WatchStatus
    {
        public int ID { get; set; }
        public string StatusName { get; set; } = null!;

        // Navigation property - bir izleme durumuna ait birden fazla UserSeries olabilir
        public ICollection<UserSeries> UserSeries { get; set; } = new List<UserSeries>();
    }
}