// Entities/UserSeriesNotification.cs
public class UserSeriesNotification
{
    public int Id { get; set; }
    public int UserID { get; set; }
    public int SerieID { get; set; }
    public bool IsNotified { get; set; }
}