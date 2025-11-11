using SeriesAppApi.Models;

public class SeriesProductionCompany
{
    public int ID { get; set; }

    public int SeriesID { get; set; }
    public Series Series { get; set; } = null!;

    public int CompanyID { get; set; } // DB'deki sütun
    public ProductionCompany ProductionCompany { get; set; } = null!;

    public string Time { get; set; } = null!;
}