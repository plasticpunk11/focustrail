class CozyDiaryEntry {
  const CozyDiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String content;
  final String mood;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class CozyDiaryDraft {
  const CozyDiaryDraft({
    required this.title,
    required this.content,
    required this.mood,
  });

  final String title;
  final String content;
  final String mood;
}
