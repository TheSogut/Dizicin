class SearchResultModel {
  final int id;
  final String title;
  final String type;
  final String? image;

  SearchResultModel({
    required this.id,
    required this.title,
    required this.type,
    this.image,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    return SearchResultModel(
      id: json['id'],
      title: json['title'],
      type: json['type'],
      image: json['image'],
    );
  }

  static List<SearchResultModel> fromList(List<dynamic> list) {
    return list.map((e) => SearchResultModel.fromJson(e)).toList();
  }
}
