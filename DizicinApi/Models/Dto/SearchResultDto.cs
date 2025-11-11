namespace SeriesAppApi.DTOs
{
    public class SearchResultDto
    {
        public int Id { get; set; }
        public string Title { get; set; } = null!;
        public string Type { get; set; } = null!; // "Film", "Dizi", "Kullanıcı"
        public string? Image { get; set; } // Base64 poster veya profil fotoğrafı
    }
}
