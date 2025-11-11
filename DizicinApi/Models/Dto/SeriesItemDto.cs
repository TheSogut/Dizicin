public class SeriesItemDto
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public string? Role { get; set; }   // Örn. "2008 - 2013"
    public string? Image { get; set; }  // Base64 Poster
}

public class SeriesGroupDto
{
    public string Status { get; set; } = "";         // "İzledikleri" vb.
    public int StatusId { get; set; }                // 1,2,3,4
    public List<SeriesItemDto> Items { get; set; } = new();
}