class Surah {
  final int id;
  final int ayahCount;
  final String anglicised;
  final String arabic;
  final String english;
  final int? lastAyahRead;
  final int juzNumber; 

  Surah({
    required this.id,
    required this.ayahCount,
    required this.anglicised,
    required this.arabic,
    required this.english,
    this.lastAyahRead,
    required this.juzNumber,
  });

Surah copyWith({
  int? id,
  int? ayahCount,
  String? anglicised,
  String? arabic,
  String? english,
  int? lastAyahRead,
  int? juzNumber,
}){
  return Surah(id: id ?? this.id,
   ayahCount: ayahCount??this.ayahCount, 
   anglicised: anglicised ??this.anglicised,
    arabic: arabic??this.arabic,
     english: english??this.english,
     lastAyahRead: lastAyahRead??this.lastAyahRead,
     juzNumber: juzNumber??this.juzNumber);
}


  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'],
      ayahCount: json['ayahCount'],
      anglicised: json['anglicised'],
      arabic: json['arabic'],
      english: json['english'],
      lastAyahRead: json['lastAyahRead'],
      juzNumber: json['juzNumber']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ayahCount': ayahCount,
      'anglicised': anglicised,
      'arabic': arabic,
      'english': english,
      'lastAyahRead': lastAyahRead,
      'juzNumber':juzNumber
    };
  }
}