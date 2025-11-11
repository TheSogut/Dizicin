using SeriesAppApi.Models;

public class SeriesGroupModel
{
    public string Status { get; set; } // örn: "Aksiyon", "Komedi"
    public List<Series> Items { get; set; }
}
