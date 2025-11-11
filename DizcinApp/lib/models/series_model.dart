class SeriesModel {
  final int id;
  final String name;
  final String? role; // "2008 - 2013"
  final String? image; // Base64

  SeriesModel({required this.id, required this.name, this.role, this.image});

  factory SeriesModel.fromJson(Map<String, dynamic> json) {
    return SeriesModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      role: json['role'] as String?,
      image: json['image'] as String?,
    );
  }
}
