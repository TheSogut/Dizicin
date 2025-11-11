using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;

namespace SeriesAppApi.Models
{
    public class News
    {
        public int ID { get; set; }
        public int UserID { get; set; }
        public DateTime PublishDate { get; set; }
        public string? Content { get; set; }
        public string? Photo { get; set; }

        // İlişkiler
        [ForeignKey("UserID")]
        public User User { get; set; } = null!;
        public ICollection<UserNewsLike> Likes { get; set; } = new List<UserNewsLike>();
        public ICollection<UserNewsComment> Comments { get; set; } = new List<UserNewsComment>();
        public ICollection<UserNewsSave> Saves { get; set; } = new List<UserNewsSave>();
    }
}
