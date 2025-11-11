using System;

namespace SeriesAppApi.Models
{
    public class Movie
    {
        public int ID { get; set; }
        public string Title { get; set; } = null!;
        public DateTime ReleaseDate { get; set; }
        public string? Description { get; set; }
        public string? Poster { get; set; }
        public string? CoverPhoto { get; set; }
        public string? ImdbID { get; set; }
    }
}