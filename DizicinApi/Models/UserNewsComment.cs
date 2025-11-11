namespace SeriesAppApi.Models
{
    public class UserNewsComment
    {
        public int ID { get; set; }
        public int UserID { get; set; }
        public int NewsID { get; set; }
        public string? Message { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public User? User { get; set; }

    }
}