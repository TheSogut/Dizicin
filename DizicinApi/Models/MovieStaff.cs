namespace SeriesAppApi.Models
{
    public class MovieStaff
    {
        public int ID { get; set; }
        public int StaffID { get; set; }
        public int MovieID { get; set; }
        public string? Role { get; set; }
    }
}