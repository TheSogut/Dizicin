public class LoginRequestDto
{
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

public class LoginResponseDto
{
    public int Id { get; set; }
    public string Username { get; set; } = string.Empty;
}
public class AvailabilityResponseDto
{
    public bool IsEmailAvailable { get; set; }
    public bool IsUsernameAvailable { get; set; }
}
