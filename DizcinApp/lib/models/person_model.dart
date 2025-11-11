class PersonModel {
  final int id;
  final String name;
  final String? role;
  final String? image;

  PersonModel({
    required this.id,
    required this.name,
    this.role,
    this.image,
  });

  factory PersonModel.fromJson(Map<String, dynamic> json) {
    return PersonModel(
      id: json['id'],
      name: json['name'],
      role: json['role'],
      image: json['image'],
    );
  }
}
