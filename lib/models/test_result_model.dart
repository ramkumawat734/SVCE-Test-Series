// models/test_result_model.dart
import 'package:test_app/models/question_model.dart';

import 'answer_model.dart';

class TestResult {
  final List<Question> questions;
  final List<Answer> answers;
  final int score;
  final int timeSpentInSeconds;
  final String topicId;
  final String difficulty;

  TestResult({
    required this.questions,
    required this.answers,
    required this.score,
    required this.timeSpentInSeconds,
    required this.topicId,
    required this.difficulty,

  });
}