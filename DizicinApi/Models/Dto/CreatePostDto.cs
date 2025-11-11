public class CreatePostDto
{
    public string Content { get; set; }
    public int? SeriesId { get; set; } // Dizi için
    public int? MovieId { get; set; }  // Film için
}
