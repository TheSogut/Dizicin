using SeriesAppApi.Models;

namespace SeriesAppApi.DTOs
{
    public static class FeedMapper
    {
        public static FeedDto MapPost(Post post, int userId)
        {
            var postSeries = post.PostSeries.FirstOrDefault();
            var postMovie = post.PostMovies.FirstOrDefault();

            return new FeedDto
            {
                Id = post.ID,
                Type = postSeries != null ? "series" : "movie",
                UserId = post.UserID,
                Username = post.User.Username!,
                UserProfilePhoto = post.User.ProfilePhoto,
                Content = post.Content,
                PostDate = post.PostDate,
                RelativeTime = GetRelativeTime(post.PostDate),

                SeriesId = postSeries?.Series.ID ?? postMovie?.Movie.ID,
                SeriesTitle = postSeries?.Series.Title ?? postMovie?.Movie.Title,
                SeriesPoster = postSeries?.Series.Poster ?? postMovie?.Movie.Poster,
                SeriesCover = postSeries?.Series.CoverPhoto ?? postMovie?.Movie.CoverPhoto,
                Channel = postSeries?.Series.Channel ?? "Film",
                PostCount = postSeries != null ? post.PostSeries.Count : post.PostMovies.Count,

                Photo = null, // sadece haberlerde var

                LikeCount = post.Likes.Count,
                CommentCount = post.Comments.Count,
                IsLiked = post.Likes.Any(l => l.UserID == userId),
                IsSaved = post.Saves.Any(s => s.UserID == userId)
            };
        }

        public static FeedDto MapNews(News news, int userId)
        {
            return new FeedDto
            {
                Id = news.ID,
                Type = "news",
                UserId = news.UserID,
                Username = news.User.Username!,
                UserProfilePhoto = news.User.ProfilePhoto,
                Content = news.Content,
                PostDate = news.PublishDate,
                RelativeTime = GetRelativeTime(news.PublishDate),

                SeriesId = null,
                SeriesTitle = null,
                SeriesPoster = null,
                SeriesCover = null,
                Channel = null,
                PostCount = null,

                Photo = news.Photo,

                LikeCount = news.Likes.Count,
                CommentCount = news.Comments.Count,
                IsLiked = news.Likes.Any(l => l.UserID == userId),
                IsSaved = news.Saves.Any(s => s.UserID == userId)
            };
        }

        private static string GetRelativeTime(DateTime dateTime)
        {
            var ts = DateTime.UtcNow - dateTime;

            if (ts.TotalSeconds < 60)
                return $"{(int)ts.TotalSeconds} saniye önce";
            if (ts.TotalMinutes < 60)
                return $"{(int)ts.TotalMinutes} dakika önce";
            if (ts.TotalHours < 24)
                return $"{(int)ts.TotalHours} saat önce";
            if (ts.TotalDays < 30)
                return $"{(int)ts.TotalDays} gün önce";
            if (ts.TotalDays < 365)
                return $"{(int)(ts.TotalDays / 30)} ay önce";

            return $"{(int)(ts.TotalDays / 365)} yıl önce";
        }
    }
}
