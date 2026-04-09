class TestAttempt {
  final String id;
  final String topicId;
  final String difficulty;
  final int score;
  final int totalQuestions;
  final int timeTakenSeconds;
  final DateTime createdAt;
  final String topicName;

  TestAttempt({
    required this.id,
    required this.topicId,
    required this.difficulty,
    required this.score,
    required this.totalQuestions,
    required this.timeTakenSeconds,
    required this.createdAt,
    required this.topicName,
  });

  factory TestAttempt.fromJson(Map<String, dynamic> json) {
    return TestAttempt(
      id: json['id'] ?? '',
      topicId: json['topic_id'] ?? '',
      difficulty: json['difficulty'] ?? '',
      score: json['score'] ?? 0,
      totalQuestions: json['total_questions'] ?? 0,
      timeTakenSeconds: json['time_taken_seconds'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      topicName: json['topic_name'] ?? 'Unknown Topic',
    );
  }
}