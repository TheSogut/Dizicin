namespace SeriesAppApi.Models
{
    public class UserNewsSave
    {
        public int ID { get; set; }
        public int UserID { get; set; }
        public int NewsID { get; set; }

        // Navigation properties
        public User User { get; set; } = null!;
        public News News { get; set; } = null!;
    }
}
