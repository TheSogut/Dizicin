namespace SeriesAppApi.Models
{
    public class UserPostLike
    {
        public int ID { get; set; }
        public int UserID { get; set; }
        public int PostID { get; set; }

        // Navigation properties
        public User User { get; set; } = null!;
        public Post Post { get; set; } = null!;
    }
}
