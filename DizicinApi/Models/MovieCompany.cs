namespace SeriesAppApi.Models
{
    public class MovieCompany
    {
        public int ID { get; set; }
        public int MovieId { get; set; }
        public int CompanyID { get; set; }
        public string Time { get; set; } = null!;

    }
}