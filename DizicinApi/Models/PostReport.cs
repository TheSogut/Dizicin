public class PostReport
{
    public int ID { get; set; }
    public int PostID { get; set; }
    public int UserID { get; set; }
    public string Reason { get; set; } = "";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
