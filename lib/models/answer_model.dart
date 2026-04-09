// models/answer_model.dart
class Answer {
  final String questionId;
  final String selectedOption;

  Answer({required this.questionId, required this.selectedOption});

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedOption': selectedOption,
    };
  }
}