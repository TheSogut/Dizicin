using SeriesAppApi.Models;

public interface ITokenService
{
    string CreateToken(User user);
}