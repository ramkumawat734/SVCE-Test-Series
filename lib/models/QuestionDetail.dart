class QuestionDetail {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? userAnswer;
  final bool isCorrect;
  final String? explanation;

  QuestionDetail({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.userAnswer,
    required this.isCorrect,
    this.explanation,
  });
}