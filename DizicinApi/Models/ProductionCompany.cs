namespace SeriesAppApi.Models
{
    public class ProductionCompany
    {
        public int ID { get; set; }
        public string CompanyName { get; set; } = null!;
        public string? Owner { get; set; }
        public DateTime? FoundationDate { get; set; }
        public string? Period { get; set; }
        public string? ProfilePhoto { get; set; }
        public string? CoverPhoto { get; set; }
        public string? AboutCompany { get; set; }

    }
}