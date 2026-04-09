import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/answer_model.dart';
import '../models/question_model.dart';

class TestProvider with ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Random _random = Random();
  VoidCallback? onTestComplete;
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  List<Answer> _answers = [];
  bool _testStarted = false;
  bool _loading = true;

  // Getters
  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  List<Answer> get answers => _answers;
  bool get testStarted => _testStarted;
  bool get loading => _loading;

  // Setters
  set currentQuestionIndex(int value) {
    _currentQuestionIndex = value;
    notifyListeners();
  }

  // Fetch questions from Supabase
  Future<void> fetchQuestions(String topicId) async {
    try {
      _loading = true;
      notifyListeners();

      // Empty topicId check
      if (topicId.isEmpty) {
        print('Error: topicId is empty');
        _questions = [];
        return;
      }

      final response = await _supabase
          .from('questions')
          .select()
          .eq('topic_id', topicId);

      // Response type check
      if (response == null) {
        print('Error: Response is null');
        _questions = [];
        return;
      }

      if (response is List) {
        if (response.isEmpty) {
          print('No questions found for topic: $topicId');
          _questions = [];
          return;
        }

        List<Question> allQuestions = [];
        for (var item in response) {
          try {
            allQuestions.add(Question.fromJson(item));
          } catch (e) {
            print('Error parsing question: $e');
          }
        }

        if (allQuestions.isNotEmpty) {
          allQuestions.shuffle(_random);
          _questions = allQuestions.length > 10
              ? allQuestions.sublist(0, 10)
              : allQuestions;
        }
      }

    } catch (error) {
      print('Error fetching questions: $error');
      _questions = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // Start test
  void startTest() {
    _testStarted = true;
    notifyListeners();
  }

  // Select answer
  void selectAnswer(String questionId, String selectedOption) {
    final existingIndex = _answers.indexWhere((a) => a.questionId == questionId);

    if (existingIndex >= 0) {
      _answers[existingIndex] = Answer(
        questionId: questionId,
        selectedOption: selectedOption,
      );
    } else {
      _answers.add(Answer(
        questionId: questionId,
        selectedOption: selectedOption,
      ));
    }

    notifyListeners();
  }

  // Next question
  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    } else {
      // Last question है, automatically submit करें
      if (onTestComplete != null) {
        onTestComplete!();
      }
    }
  }

  // Previous question
  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  // Calculate score
  int calculateScore() {
    if (_questions.isEmpty || _answers.isEmpty) return 0;

    int correctAnswers = 0;

    for (final answer in _answers) {
      final question = _questions.firstWhere(
            (q) => q.id == answer.questionId,
        orElse: () => Question(
          id: '',
          questionText: '',
          optionA: '',
          optionB: '',
          optionC: '',
          optionD: '',
          correctAnswer: '',
          explanation: '',
          timeLimitMinutes: 0,
          topicId: '',
          difficultyLevel: '',
        ),
      );

      if (question.id.isNotEmpty &&
          question.correctAnswer.toLowerCase() == answer.selectedOption.toLowerCase()) {
        correctAnswers++;
      }
    }

    return ((correctAnswers / _questions.length) * 100).round();
  }

  // Get current answer
  String getCurrentAnswer() {
    if (_currentQuestionIndex >= _questions.length) return '';

    final currentQuestion = _questions[_currentQuestionIndex];
    final answer = _answers.firstWhere(
          (a) => a.questionId == currentQuestion.id,
      orElse: () => Answer(questionId: '', selectedOption: ''),
    );

    return answer.selectedOption;
  }

  // Reset test
  void resetTest() {
    _questions = [];
    _currentQuestionIndex = 0;
    _answers = [];
    _testStarted = false;
    _loading = true;
    notifyListeners();
  }
}






// kuch bhi huaa to chalu code ye hai
// import 'dart:math';
// import 'package:flutter/foundation.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../models/answer_model.dart';
// import '../models/question_model.dart';
//
// class TestProvider with ChangeNotifier {
//   final SupabaseClient _supabase = Supabase.instance.client;
//   final Random _random = Random();
//   VoidCallback? onTestComplete;
//   List<Question> _questions = [];
//   int _currentQuestionIndex = 0;
//   List<Answer> _answers = [];
//   int _questionTimeRemaining = 0;
//   bool _testStarted = false;
//   bool _loading = true;
//   Set<int> _answeredQuestions = {};
//   Set<int> _completedQuestions = {};
//
//   // Getters
//   List<Question> get questions => _questions;
//   int get currentQuestionIndex => _currentQuestionIndex;
//   List<Answer> get answers => _answers;
//   int get questionTimeRemaining => _questionTimeRemaining;
//   bool get testStarted => _testStarted;
//   bool get loading => _loading;
//   Set<int> get answeredQuestions => _answeredQuestions;
//   Set<int> get completedQuestions => _completedQuestions;
//
//   // Setters
//   set currentQuestionIndex(int value) {
//     _currentQuestionIndex = value;
//     notifyListeners();
//   }
//
//   set questionTimeRemaining(int value) {
//     _questionTimeRemaining = value;
//     notifyListeners();
//   }
//
//   // Fetch questions from Supabase (without difficulty filter)
//   // Debugging के लिए TestProvider में fetchQuestions method modify करें
//   Future<void> fetchQuestions(String topicId) async {
//     try {
//       _loading = true;
//       notifyListeners();
//
//       // Empty topicId check
//       if (topicId.isEmpty) {
//         print('Error: topicId is empty');
//         _questions = [];
//         return;
//       }
//
//       final response = await _supabase
//           .from('questions')
//           .select()
//           .eq('topic_id', topicId);
//
//       // Response type check
//       if (response == null) {
//         print('Error: Response is null');
//         _questions = [];
//         return;
//       }
//
//       if (response is List) {
//         if (response.isEmpty) {
//           print('No questions found for topic: $topicId');
//           _questions = [];
//           return;
//         }
//
//         List<Question> allQuestions = [];
//         for (var item in response) {
//           try {
//             allQuestions.add(Question.fromJson(item));
//           } catch (e) {
//             print('Error parsing question: $e');
//           }
//         }
//
//         if (allQuestions.isNotEmpty) {
//           allQuestions.shuffle(_random);
//           _questions = allQuestions.length > 10
//               ? allQuestions.sublist(0, 10)
//               : allQuestions;
//
//           _questionTimeRemaining = _questions[0].timeLimitMinutes * 60;
//         }
//       }
//
//     } catch (error) {
//       print('Error fetching questions: $error');
//       _questions = [];
//     } finally {
//       _loading = false;
//       notifyListeners();
//     }
//   }
//
//   // Reset timer for specific question
//   void resetTimerForQuestion(int questionIndex) {
//     if (questionIndex >= 0 && questionIndex < _questions.length) {
//       _questionTimeRemaining = _questions[questionIndex].timeLimitMinutes * 60;
//       notifyListeners();
//     }
//   }
//
//   // Start test
//   void startTest() {
//     _testStarted = true;
//     notifyListeners();
//   }
//
//   // Select answer
//   void selectAnswer(String questionId, String selectedOption) {
//     final existingIndex = _answers.indexWhere((a) => a.questionId == questionId);
//
//     if (existingIndex >= 0) {
//       _answers[existingIndex] = Answer(
//         questionId: questionId,
//         selectedOption: selectedOption,
//       );
//     } else {
//       _answers.add(Answer(
//         questionId: questionId,
//         selectedOption: selectedOption,
//       ));
//     }
//
//     _answeredQuestions.add(_currentQuestionIndex);
//     notifyListeners();
//   }
//
//   // Next question
//   // test_provider.dart में nextQuestion method update करें
//   void nextQuestion() {
//     _completedQuestions.add(_currentQuestionIndex);
//
//     if (_currentQuestionIndex < _questions.length - 1) {
//       _currentQuestionIndex++;
//       _questionTimeRemaining = _questions[_currentQuestionIndex].timeLimitMinutes * 60;
//       notifyListeners();
//     } else {
//       // Last question है, automatically submit करें
//       if (onTestComplete != null) {
//         onTestComplete!();
//       }
//     }
//   }
//
// // नया method add करें
//   void _submitTest() {
//     // Test complete हो गया, यहाँ आप result screen पर navigate कर सकते हैं
//     // या callback use कर सकते हैं
//     print('Test completed automatically after last question');
//     // आप यहाँ एक callback function भी call कर सकते हैं
//   }
//
//   // Update timer
//   void updateTimer() {
//     if (_questionTimeRemaining > 0) {
//       _questionTimeRemaining--;
//     }
//     notifyListeners();
//   }
//
//   // Calculate score
//   int calculateScore() {
//     if (_questions.isEmpty || _answers.isEmpty) return 0;
//
//     int correctAnswers = 0;
//
//     for (final answer in _answers) {
//       final question = _questions.firstWhere(
//             (q) => q.id == answer.questionId,
//         orElse: () => Question(
//           id: '',
//           questionText: '',
//           optionA: '',
//           optionB: '',
//           optionC: '',
//           optionD: '',
//           correctAnswer: '',
//           explanation: '',
//           timeLimitMinutes: 0,
//           topicId: '',
//           difficultyLevel: '',
//         ),
//       );
//
//       if (question.id.isNotEmpty &&
//           question.correctAnswer.toLowerCase() == answer.selectedOption.toLowerCase()) {
//         correctAnswers++;
//       }
//     }
//
//     return ((correctAnswers / _questions.length) * 100).round();
//   }
//
//   // Get current answer
//   String getCurrentAnswer() {
//     if (_currentQuestionIndex >= _questions.length) return '';
//
//     final currentQuestion = _questions[_currentQuestionIndex];
//     final answer = _answers.firstWhere(
//           (a) => a.questionId == currentQuestion.id,
//       orElse: () => Answer(questionId: '', selectedOption: ''),
//     );
//
//     return answer.selectedOption;
//   }
//
//   // Reset test
//   // test_provider.dart में निम्नलिखित method add करें
//   void resetTest() {
//     _questions = [];
//     _currentQuestionIndex = 0;
//     _answers = [];
//     _questionTimeRemaining = 0;
//     _testStarted = false;
//     _loading = true;
//     _answeredQuestions = {};
//     _completedQuestions = {};
//     notifyListeners();
//   }
// }