class Word {
  final String wordArabic;
  final String wordTranslation;
  final String wordTransliteration;
  final int wordNumberInAyah;

  Word({
    required this.wordArabic,
    required this.wordTranslation,
    required this.wordTransliteration,
    required this.wordNumberInAyah,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      wordArabic: json['word_arabic'],
      wordTranslation: json['word_translation'],
      wordTransliteration: json['word_transliteration'],
      wordNumberInAyah: json['word_number_in_ayah'],
    );
  }
}

class Ayah {
  final int ayah;
  final int surah;
  final String fullArabic;
  final String fullTranslation;
  final String fullTransliteration;
  final List<Word> words;

  Ayah({
    required this.ayah,
    required this.surah,
    required this.fullArabic,
    required this.fullTranslation,
    required this.fullTransliteration,
    required this.words,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    var wordsList = (json['words'] as List)
        .map((w) => Word.fromJson(w))
        .toList();

    return Ayah(
      ayah: json['meta']['ayah'],
      surah: json['meta']['surah'],
      fullArabic: json['fullArabic'],
      fullTranslation: json['fullTranslation'],
      fullTransliteration: json['fullTransliteration'],
      words: wordsList,
    );
  }
}