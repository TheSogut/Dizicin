public class UserProfileDto
{
    public int UserID { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Username { get; set; } = string.Empty;
    public string? ProfilePhoto { get; set; }
    public string? CoverPhoto { get; set; }
    public string? Biography { get; set; }
    public string RegisterDateFormatted { get; set; } = string.Empty;
    public int FollowersCount { get; set; }
    public int FollowingCount { get; set; }
    public string Email { get; set; } = string.Empty;
    public string Gender { get; set; } = string.Empty;

    // ✅ Hesaplanmış property
    public bool IsFollowing { get; set; }
}
