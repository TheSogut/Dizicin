using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SeriesAppApi.Data;
using SeriesAppApi.Models;

namespace SeriesAppApi.Controllers
{
    [ApiController]
    [Route("api/users/{userId}")]
    public class UserFollowController : ControllerBase
    {
        private readonly AppDbContext _context;

        public UserFollowController(AppDbContext context)
        {
            _context = context;
        }
        
        [Authorize]
        [HttpGet("followers")]
        public async Task<IActionResult> GetFollowers(int userId)
        {
            var followers = await _context.UserFollow
                .Where(f => f.FollowingID == userId)
                .Include(f => f.Follower)
                .Select(f => new
                {
                    f.Follower.ID,
                    f.Follower.Username,
                    FullName = f.Follower.FirstName + " " + f.Follower.LastName,
                    f.Follower.ProfilePhoto
                })
                .ToListAsync();

            return Ok(followers);
        }
        [Authorize]
        [HttpGet("following")]
        public async Task<IActionResult> GetFollowing(int userId)
        {
            var following = await _context.UserFollow
                .Where(f => f.FollowerID == userId)
                .Include(f => f.Following)
                .Select(f => new
                {
                    f.Following.ID,
                    f.Following.Username,
                    FullName = f.Following.FirstName + " " + f.Following.LastName,
                    f.Following.ProfilePhoto
                })
                .ToListAsync();

            return Ok(following);
        }

        // Takip et
        [HttpPost("{targetUserId}/follow")]
        public async Task<IActionResult> FollowUser(int userId, int targetUserId)
        {
            if (userId == targetUserId)
                return BadRequest("Kendi kendini takip edemezsin.");

            var exists = await _context.UserFollow
                .AnyAsync(f => f.FollowerID == userId && f.FollowingID == targetUserId);

            if (exists)
                return BadRequest("Zaten takip ediyorsun.");

            var follow = new UserFollow
            {
                FollowerID = userId,
                FollowingID = targetUserId
            };

            _context.UserFollow.Add(follow);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Takip edildi" });
        }

        // Takipten çık
        [HttpDelete("{targetUserId}/unfollow")]
        public async Task<IActionResult> UnfollowUser(int userId, int targetUserId)
        {
            var follow = await _context.UserFollow
                .FirstOrDefaultAsync(f => f.FollowerID == userId && f.FollowingID == targetUserId);

            if (follow == null)
                return NotFound("Takip edilmiyor.");

            _context.UserFollow.Remove(follow);
            await _context.SaveChangesAsync();

            return Ok(new { message = "Takipten çıkıldı" });
        }
    }
}
