namespace SeriesAppApi.Models
{
    public class SeriesStaff
    {
        public int ID { get; set; }
        public int StaffID { get; set; }
        public int SeriesID { get; set; }
        public string? Role { get; set; }
    }
}