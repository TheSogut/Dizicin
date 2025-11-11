class GenreContentModel {
  final String genre;
  final List<ContentItemModel> items;

  GenreContentModel({required this.genre, required this.items});

  factory GenreContentModel.fromJson(Map<String, dynamic> json) {
    return GenreContentModel(
      genre: json['genre'],
      items:
          (json['items'] as List)
              .map((e) => ContentItemModel.fromJson(e))
              .toList(),
    );
  }

  static List<GenreContentModel> fromList(List<dynamic> list) {
    return list.map((e) => GenreContentModel.fromJson(e)).toList();
  }
}

class ContentItemModel {
  final int id;
  final String title;
  final String type;
  final String? poster;
  final DateTime? startDate; // Dizi için
  final DateTime? endDate; // Dizi için
  final DateTime? releaseDate; // Film için

  ContentItemModel({
    required this.id,
    required this.title,
    required this.type,
    this.poster,
    this.startDate,
    this.endDate,
    this.releaseDate,
  });

  factory ContentItemModel.fromJson(Map<String, dynamic> json) {
    return ContentItemModel(
      id: json['id'],
      title: json['title'],
      type: json['type'],
      poster: json['poster'],
      startDate:
          json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      releaseDate:
          json['releaseDate'] != null
              ? DateTime.parse(json['releaseDate'])
              : null,
    );
  }
}
