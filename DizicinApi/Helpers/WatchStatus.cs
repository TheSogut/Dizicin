public enum WatchStatuss
{
    Watched = 1,        // İzledikleri
    Watching = 2,       // Şu an izledikleri
    PlanToWatch = 3,    // İzleyecekleri
    Dropped = 4         // Yarım bıraktıkları
}

public static class WatchStatusHelper
{
    public static string ToDisplayName(int statusId) => statusId switch
    {
        (int)WatchStatuss.Watched => "İzledikleri",
        (int)WatchStatuss.Watching => "Şu an izledikleri",
        (int)WatchStatuss.PlanToWatch => "İzleyecekleri",
        (int)WatchStatuss.Dropped => "Yarım bıraktıkları",
        _ => "Bilinmiyor"
    };
}