namespace SeriesAppApi.Models
{
    public class User
    {
        public int ID { get; set; }
        public string? FirstName { get; set; } = null!;
        public string? LastName { get; set; } = null!;
        public string? Username { get; set; } = null!;
        public string? Email { get; set; } = null!;
        public DateTime BirthDate { get; set; }
        public string? Password { get; set; } = null!;
        public string? Gender { get; set; } = null!;
        public string? ProfilePhoto { get; set; }
        public string? CoverPhoto { get; set; }
        public string? Biography { get; set; }
        public DateTime RegisterDate { get; set; }
    }
}
