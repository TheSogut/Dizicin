class SeriesDetail {
  final int id;
  final String title;
  final String? coverPhoto;
  final String? poster;
  final String? description;
  final String channel;
  final int? seasonCount;
  final int? episodeCount;
  final String releaseInfo;
  final String? imdbId;

  SeriesDetail({
    required this.id,
    required this.title,
    this.coverPhoto,
    this.poster,
    this.description,
    required this.channel,
    this.seasonCount,
    this.episodeCount,
    required this.releaseInfo,
    this.imdbId,
  });

  factory SeriesDetail.fromJson(Map<String, dynamic> json) {
    return SeriesDetail(
      id: json['id'],
      title: json['title'],
      coverPhoto: json['coverPhoto'],
      poster: json['poster'],
      description: json['description'],
      channel: json['channel'],
      seasonCount: json['seasonCount'],
      episodeCount: json['episodeCount'],
      releaseInfo: json['releaseInfo'],
      imdbId: json["imdbID"], // null olabilir
    );
  }
}
