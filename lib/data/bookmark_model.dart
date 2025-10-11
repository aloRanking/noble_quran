import 'dart:convert';

class BookmarkModel {
  final int surahId;
  final String surahName;
  final int ayahNumber;
  final bool isHighlighted;
  final String? highlightColor;
  final List<String> tags;
  final DateTime timestamp;

  BookmarkModel({
    required this.surahId,
    required this.surahName,
    required this.ayahNumber,
    this.isHighlighted = false,
    this.highlightColor,
    this.tags = const [],
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'surahId': surahId,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'isHighlighted': isHighlighted,
        'highlightColor': highlightColor,
        'tags': tags,
        'timestamp': timestamp.toIso8601String(),
      };

  factory BookmarkModel.fromJson(Map<String, dynamic> json) => BookmarkModel(
        surahId: json['surahId'],
        surahName: json['surahName'],
        ayahNumber: json['ayahNumber'],
        isHighlighted: json['isHighlighted'] ?? false,
        highlightColor: json['highlightColor'],
        tags: List<String>.from(json['tags'] ?? []),
        timestamp: DateTime.parse(json['timestamp']),
      );

BookmarkModel copyWith({
  bool? isHighlighted,
  String? highlightColor,
  List<String>? tags,
}) {
  return BookmarkModel(
    surahId: surahId,
    surahName: surahName,
    ayahNumber: ayahNumber,
    isHighlighted: isHighlighted ?? this.isHighlighted,
    highlightColor: highlightColor ?? this.highlightColor,
    tags: tags ?? this.tags,
    timestamp: timestamp,
  );
}

}