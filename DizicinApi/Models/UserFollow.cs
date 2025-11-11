using System.ComponentModel.DataAnnotations.Schema;

namespace SeriesAppApi.Models
{
    public class UserFollow
    {
        public int ID { get; set; }
        public int FollowerID { get; set; }
        public int FollowingID { get; set; }

        [ForeignKey("FollowerID")]
        public User Follower { get; set; } = null!;

        [ForeignKey("FollowingID")]
        public User Following { get; set; } = null!;
    }
}
