using System;
using System.Collections.Generic;

namespace SeriesAppApi.Models
{
    public class Series
    {
        public int ID { get; set; }
        public string Title { get; set; } = null!;
        public DateTime StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public string? Description { get; set; }
        public string Channel { get; set; } = null!;
        public int? SeasonCount { get; set; }
        public int? EpisodeCount { get; set; }
        public string? Poster { get; set; }
        public string? CoverPhoto { get; set; }
        public string? ImdbID { get; set; }

        // ✅ Navigation Properties
        public ICollection<SeriesChannel> SeriesChannels { get; set; } = new List<SeriesChannel>();
        public ICollection<SeriesProductionCompany> SeriesProductionCompanies { get; set; } = new List<SeriesProductionCompany>();
    }
}