class Surah {
  final int id;
  final int ayahCount;
  final String anglicised;
  final String arabic;
  final String english;

  Surah({
    required this.id,
    required this.ayahCount,
    required this.anglicised,
    required this.arabic,
    required this.english,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'],
      ayahCount: json['ayahCount'],
      anglicised: json['anglicised'],
      arabic: json['arabic'],
      english: json['english'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ayahCount': ayahCount,
      'anglicised': anglicised,
      'arabic': arabic,
      'english': english,
    };
  }
}