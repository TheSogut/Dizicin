class MovieDetail {
  final int id;
  final String title;
  final String? coverPhoto;
  final String? poster;
  final String? description;
  final String releaseInfo;
  final String? imdbId;

  MovieDetail({
    required this.id,
    required this.title,
    this.coverPhoto,
    this.poster,
    this.description,
    required this.releaseInfo,
    this.imdbId,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    return MovieDetail(
      id: json['id'],
      title: json['title'],
      coverPhoto: json['coverPhoto'],
      poster: json['poster'],
      description: json['description'],
      releaseInfo: json['releaseInfo'],
      imdbId: json['imdbID'],
    );
  }
}
