namespace SeriesAppApi.DTOs
{
    public class GenreContentDto
    {
        public string Genre { get; set; } = null!;
        public List<ContentItemDto> Items { get; set; } = new();
    }

    public class ContentItemDto
    {
        public int Id { get; set; }
        public string Title { get; set; } = null!;
        public string? Poster { get; set; }
        public string Type { get; set; } = null!;
        public DateTime? StartDate { get; set; }   // Dizi için
        public DateTime? EndDate { get; set; }     // Dizi için
        public DateTime? ReleaseDate { get; set; } // Film için
    }

}
