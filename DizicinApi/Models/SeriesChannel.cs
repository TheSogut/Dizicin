using SeriesAppApi.Models;

public class SeriesChannel
{
    public int ID { get; set; }
    public int SeriesID { get; set; }
    public int ChannelID { get; set; }
    public string Time { get; set; } = null!;

    // Navigation
    public Series Series { get; set; } = null!;
    public Channel Channel { get; set; } = null!;
}