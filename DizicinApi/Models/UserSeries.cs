namespace SeriesAppApi.Models
{
    public class UserSeries
    {
        public int ID { get; set; }

        // Foreign Keys
        public int UserID { get; set; }
        public int SeriesID { get; set; }
        public int WatchStatusID { get; set; }

        // Navigation properties
        public User? User { get; set; }
        public Series? Series { get; set; }
        public WatchStatus? WatchStatus { get; set; }
    }
}