import 'dart:convert';

class StaffDetail {
  final int actorId;
  final String fullName;
  final DateTime? birthDate;
  final int age;
  final String? profilePhoto;
  final String? coverPhoto;
  final String? biography;
  final int seriesCount;
  final int movieCount;
  final List<Work> series;
  final List<Work> movies;
  final List<Award> awards;
  final List<StaffNews> news;

  StaffDetail({
    required this.actorId,
    required this.fullName,
    required this.birthDate,
    required this.age,
    required this.profilePhoto,
    required this.coverPhoto,
    required this.biography,
    required this.seriesCount,
    required this.movieCount,
    required this.series,
    required this.movies,
    required this.awards,
    required this.news,
  });

  factory StaffDetail.fromJson(Map<String, dynamic> json) {
    DateTime? parseBirthDate(dynamic v) {
      if (v == null) return null;
      if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
      if (v is DateTime) return v;
      return null;
    }

    List<dynamic> _list(dynamic v) => (v is List) ? v : const [];

    return StaffDetail(
      actorId: (json['actorId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName']?.toString() ?? "",
      birthDate: parseBirthDate(json['birthDate']),
      age: (json['age'] as num?)?.toInt() ?? 0,
      profilePhoto: json['profilePhoto'] as String?,
      coverPhoto: json['coverPhoto'] as String?,
      biography: json['biography'] as String?,
      seriesCount: (json['seriesCount'] as num?)?.toInt() ?? 0,
      movieCount: (json['movieCount'] as num?)?.toInt() ?? 0,
      series:
          _list(
            json['series'],
          ).map((e) => Work.fromJson(e as Map<String, dynamic>)).toList(),
      movies:
          _list(
            json['movies'],
          ).map((e) => Work.fromJson(e as Map<String, dynamic>)).toList(),
      awards:
          _list(
            json['awards'],
          ).map((e) => Award.fromJson(e as Map<String, dynamic>)).toList(),
      news:
          _list(
            json['news'],
          ).map((e) => StaffNews.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'actorId': actorId,
      'fullName': fullName,
      'birthDate': birthDate?.toIso8601String(),
      'age': age,
      'profilePhoto': profilePhoto,
      'coverPhoto': coverPhoto,
      'biography': biography,
      'seriesCount': seriesCount,
      'movieCount': movieCount,
      'series': series.map((e) => e.toJson()).toList(),
      'movies': movies.map((e) => e.toJson()).toList(),
      'awards': awards.map((e) => e.toJson()).toList(),
      'news': news.map((e) => e.toJson()).toList(),
    };
  }

  static StaffDetail fromRawJson(String source) =>
      StaffDetail.fromJson(jsonDecode(source) as Map<String, dynamic>);
  String toRawJson() => jsonEncode(toJson());
}

class Work {
  final int id;
  final String title;
  final String? poster;
  final int year;

  Work({
    required this.id,
    required this.title,
    required this.poster,
    required this.year,
  });

  factory Work.fromJson(Map<String, dynamic> json) {
    return Work(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? "",
      poster: json['poster'] as String?,
      year: (json['year'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'poster': poster,
    'year': year,
  };
}

class Award {
  final String awardName;
  final int year;

  Award({required this.awardName, required this.year});

  factory Award.fromJson(Map<String, dynamic> json) {
    return Award(
      awardName: json['awardName']?.toString() ?? "",
      year: (json['year'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'awardName': awardName, 'year': year};
}

class StaffNews {
  final String title;
  final String? photo;
  final DateTime publishDate;

  StaffNews({
    required this.title,
    required this.photo,
    required this.publishDate,
  });

  factory StaffNews.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
      if (v is DateTime) return v;
      return null;
    }

    return StaffNews(
      title: json['title']?.toString() ?? "",
      photo: json['photo'] as String?,
      publishDate: parseDate(json['publishDate']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'photo': photo,
    'publishDate': publishDate.toIso8601String(),
  };
}
