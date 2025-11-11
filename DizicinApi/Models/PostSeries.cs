using System;

namespace SeriesAppApi.Models
{
    public class PostSeries
    {
        public int ID { get; set; }

        // Foreign Keys
        public int PostId { get; set; }
        public int SeriesId { get; set; }

        // Navigation Properties
        public Post Post { get; set; } = null!;
        public Series Series { get; set; } = null!;
    }
}