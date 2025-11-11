using System;
using System.Collections.Generic;

namespace SeriesAppApi.Models
{
    public class Post
    {
        public int ID { get; set; }
        public int UserID { get; set; }
        public DateTime PostDate { get; set; }
        public string? Content { get; set; }

        // İlişkiler
        public User User { get; set; } = null!;

        public ICollection<UserPostLike> Likes { get; set; } = new List<UserPostLike>();
        public ICollection<UserPostComment> Comments { get; set; } = new List<UserPostComment>();
        public ICollection<UserPostSave> Saves { get; set; } = new List<UserPostSave>();

        // Yeni navigation'lar
        public ICollection<PostSeries> PostSeries { get; set; } = new List<PostSeries>();
        public ICollection<PostMovie> PostMovies { get; set; } = new List<PostMovie>();
    }
}