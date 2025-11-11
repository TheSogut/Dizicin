using System;

namespace SeriesAppApi.Models
{
    public class PostMovie
    {
        public int ID { get; set; }

        // Foreign Keys
        public int PostId { get; set; }
        public int MovieId { get; set; }

        // Navigation Properties
        public Post Post { get; set; } = null!;
        public Movie Movie { get; set; } = null!;
    }
}