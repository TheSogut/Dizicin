namespace SeriesAppApi.Models
{
    public class UserMovie
    {
        public int ID { get; set; }

        // Foreign Keys
        public int UserID { get; set; }
        public int MovieID { get; set; }
        public int WatchStatusID { get; set; }

        // Navigation properties
        public User? User { get; set; }
        public Movie? Movie { get; set; }
        public WatchStatus? WatchStatus { get; set; }
    }
}