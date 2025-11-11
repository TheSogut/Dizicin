namespace SeriesAppApi.Models
{
    public class SeriesGenre
    {
        public int ID { get; set; }
        public int SeriesID { get; set; }
        public int GenreID { get; set; }

        // Navigation properties
        public Series Series { get; set; }   // Seri bilgisi
        public Genre Genre { get; set; }     // Tür bilgisi
    }
}
