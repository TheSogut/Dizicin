using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Hosting;
using SeriesAppApi.Models;
using System.Collections.Generic;

namespace SeriesAppApi.Data
{
    public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
    {
        public DbSet<User> User { get; set; }
        public DbSet<News> News { get; set; }
        public DbSet<UserFollow> UserFollow { get; set; }
        public DbSet<UserSeries> UserSeries { get; set; }
        public DbSet<UserMovie> UserMovie { get; set; }
        public DbSet<Series> Series { get; set; }
        public DbSet<Movie> Movie { get; set; }
        public DbSet<Post> Post { get; set; }
        public DbSet<PostMovie> PostMovie { get; set; }
        public DbSet<PostSeries> PostSeries { get; set; }
        public DbSet<Actor> Actor { get; set; }
        public DbSet<Staff> Staff { get; set; }
        public DbSet<Channel> Channel { get; set; }
        public DbSet<ProductionCompany> ProductionCompany { get; set; }
        public DbSet<SeriesActor> SeriesActor { get; set; }
        public DbSet<MovieActor> MovieActor { get; set; }
        public DbSet<MovieStaff> MovieStaff { get; set; }
        public DbSet<MovieNews> MovieNews { get; set; }
        public DbSet<SeriesNews> SeriesNews { get; set; }
        public DbSet<ActorNews> ActorNews { get; set; }
        public DbSet<StaffNews> StaffNews { get; set; }
        public DbSet<SeriesStaff> SeriesStaff { get; set; }
        public DbSet<SeriesGenre> SeriesGenre { get; set; }
        public DbSet<Genre> Genre { get; set; }
        public DbSet<MovieGenre> MovieGenre { get; set; }
        public DbSet<SeriesAward> SeriesAward { get; set; }
        public DbSet<SeriesChannel> SeriesChannel { get; set; }
        public DbSet<SeriesProductionCompany> SeriesProductionCompany { get; set; }
        public DbSet<MovieCompany> MovieCompany { get; set; }
        public DbSet<ActorAward> ActorAward { get; set; }
        public DbSet<StaffAward> StaffAward { get; set; }
        public DbSet<MovieAwards> MovieAwards { get; set; }
        public DbSet<MovieRating> MovieRating { get; set; }
        public DbSet<SerieRating> SerieRating { get; set; }
        public DbSet<SeriesRating> SeriesRating { get; set; }
        public DbSet<WatchStatus> WatchStatus { get; set; }
        public DbSet<UserPostLike> UserPostLike { get; set; }
        public DbSet<UserPostComment> UserPostComment { get; set; }
        public DbSet<UserPostSave> UserPostSave { get; set; }
        public DbSet<UserNewsSave> UserNewsSave { get; set; }
        public DbSet<UserNewsComment> UserNewsComment { get; set; }
        public DbSet<UserNewsLike> UserNewsLike { get; set; }
        public DbSet<UserSeriesNotification> UserSerieNotification { get; set; }
        public DbSet<UserMovieNotification> UserMovieNotification { get; set; }
        public DbSet<UserActorNotification> UserActorNotification { get; set; }
        public DbSet<UserPostComment> UserPostComments { get; set; }
        public DbSet<PostReport> PostReport { get; set; }


        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<News>()
                .HasOne<User>()
                .WithMany()
                .HasForeignKey(n => n.UserID);
            modelBuilder.Entity<User>()
                .HasIndex(u => u.Email)
                .IsUnique();
            modelBuilder.Entity<User>()
                .HasIndex(u => u.Username)
                .IsUnique();
            modelBuilder.Entity<UserFollow>()
                .HasOne(f => f.Follower)
                .WithMany()
                .HasForeignKey(f => f.FollowerID)
                .OnDelete(DeleteBehavior.Restrict);
            modelBuilder.Entity<UserFollow>()
                .HasOne(f => f.Following)
                .WithMany()
                .HasForeignKey(f => f.FollowingID)
                .OnDelete(DeleteBehavior.Restrict);
            base.OnModelCreating(modelBuilder);
            modelBuilder.Entity<UserPostComment>()
                .HasOne(c => c.User)
                .WithMany()
                .HasForeignKey(c => c.UserID)
                .OnDelete(DeleteBehavior.Cascade);
            modelBuilder.Entity<UserNewsComment>()
            .HasOne(c => c.User)
            .WithMany()
            .HasForeignKey(c => c.UserID)
            .OnDelete(DeleteBehavior.Cascade);
            modelBuilder.Entity<News>()
            .HasOne(n => n.User)
            .WithMany() // veya .WithMany(u => u.NewsList) eğer collection property varsa
            .HasForeignKey(n => n.UserID);
            modelBuilder.Entity<SeriesProductionCompany>()
           .HasOne(spc => spc.ProductionCompany)
           .WithMany()
           .HasForeignKey(spc => spc.CompanyID); // ✅ EF Core artık CompanyID'yi kullanacak

            modelBuilder.Entity<SeriesChannel>()
            .HasOne(sc => sc.Channel)
            .WithMany()
            .HasForeignKey(sc => sc.ChannelID);


        }

    }
}
