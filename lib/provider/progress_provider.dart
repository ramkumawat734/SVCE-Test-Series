import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import '../models/QuestionDetail.dart';
import '../models/TestAttempt.dart';

class ProgressProvider with ChangeNotifier {
  List<TestAttempt> _attempts = [];
  Map<String, List<QuestionDetail>> _questionDetails = {};
  Set<String> _expandedAttempts = {};
  bool _loading = true;
  String _errorMessage = '';

  // Stats
  int _totalTests = 0;
  double _avgScore = 0;
  double _bestScore = 0;
  int _totalTimeSpent = 0;

  List<TestAttempt> get attempts => _attempts;
  bool get loading => _loading;
  String get errorMessage => _errorMessage;
  int get totalTests => _totalTests;
  double get avgScore => _avgScore;
  double get bestScore => _bestScore;
  int get totalTimeSpent => _totalTimeSpent;

  bool isExpanded(String attemptId) => _expandedAttempts.contains(attemptId);
  List<QuestionDetail>? getQuestionDetails(String attemptId) => _questionDetails[attemptId];

  ProgressProvider() {
    _fetchTestAttempts().then((_) {
      // Pre-fetch details for top 3 attempts
      for (var attempt in _attempts.take(3)) {
        _fetchQuestionDetails(attempt.id);
      }
    });
  }

  Future<void> refreshData() async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();
    await _fetchTestAttempts();
  }

  Future<void> _fetchTestAttempts() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        _loading = false;
        _errorMessage = 'User not logged in';
        notifyListeners();
        return;
      }

      final response = await Supabase.instance.client
          .from('test_attempts')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(20); // Limit to 20 attempts for performance

      if (response is List) {
        final topicIds = response.map((attempt) => attempt['topic_id'] as String).toSet().toList();
        final Map<String, String> topicNameMap = {};

        if (topicIds.isNotEmpty) {
          final topicsResponse = await Supabase.instance.client
              .from('topics')
              .select('id, name')
              .inFilter('id', topicIds);

          if (topicsResponse is List) {
            for (var topic in topicsResponse) {
              topicNameMap[topic['id'] as String] = topic['name'] as String;
            }
          }
        }

        final List<TestAttempt> attempts = response.map((item) {
          final topicId = item['topic_id'] as String;
          final topicName = topicNameMap[topicId] ?? 'Unknown Topic';

          return TestAttempt(
            id: item['id'] as String,
            topicId: topicId,
            difficulty: item['difficulty'] as String,
            score: (item['score'] as num).toInt(),
            totalQuestions: (item['total_questions'] as num).toInt(),
            timeTakenSeconds: (item['time_taken_seconds'] as num).toInt(),
            createdAt: DateTime.parse(item['created_at'] as String),
            topicName: topicName,
          );
        }).toList();

        _attempts = attempts;
        _calculateStats(attempts);
      } else {
        _errorMessage = 'Unexpected response format from server';
      }

      _loading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to fetch test attempts: $e';
      _loading = false;
      notifyListeners();
    }
  }

  void _calculateStats(List<TestAttempt> attempts) {
    if (attempts.isEmpty) {
      _totalTests = 0;
      _avgScore = 0;
      _bestScore = 0;
      _totalTimeSpent = 0;
      return;
    }

    _totalTests = attempts.length;
    _totalTimeSpent = attempts.fold(0, (int sum, attempt) => sum + attempt.timeTakenSeconds);

    // Calculate total percentage correctly
    final double totalPercentage = attempts.fold(0.0, (double sum, attempt) {
      return sum + attempt.score.toDouble(); // Convert to double
    });

    // Average calculate karo
    _avgScore = totalPercentage / attempts.length;

    // Best score calculate karo - convert to double before comparison
    _bestScore = attempts.fold(0.0, (double max, attempt) {
      final double scoreAsDouble = attempt.score.toDouble();
      return scoreAsDouble > max ? scoreAsDouble : max;
    });

    // Debugging ke liye print statements
    print('total test: $_totalTests');
    print('total time: $_totalTimeSpent');
    print('total percentage : $totalPercentage');
    print('best score : $_bestScore');
  }

  Future<void> toggleAttemptExpansion(String attemptId, bool expanded) async {
    if (expanded) {
      _expandedAttempts.add(attemptId);
      if (_questionDetails[attemptId] == null) {
        await _fetchQuestionDetails(attemptId);
      }
    } else {
      _expandedAttempts.remove(attemptId);
    }
    notifyListeners();
  }

  Future<void> _fetchQuestionDetails(String attemptId) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      final response = await Supabase.instance.client
          .from('test_attempts')
          .select('questions_data, answers_data')
          .eq('id', attemptId)
          .single();

      if (response is Map<String, dynamic>) {
        List<dynamic> questions = [];
        dynamic answers;

        if (response['questions_data'] is String) {
          try {
            questions = json.decode(response['questions_data']);
          } catch (e) {
            questions = [];
          }
        } else if (response['questions_data'] is List) {
          questions = response['questions_data'];
        } else {
          questions = [];
        }

        if (response['answers_data'] is String) {
          try {
            answers = json.decode(response['answers_data']);
          } catch (e) {
            answers = [];
          }
        } else if (response['answers_data'] is List) {
          answers = response['answers_data'];
        } else if (response['answers_data'] is Map) {
          answers = response['answers_data'];
        } else {
          answers = [];
        }

        final List<QuestionDetail> processedDetails = _processQuestionDetails(questions, answers);
        _questionDetails[attemptId] = processedDetails;
      } else {
        _questionDetails[attemptId] = [];
      }

      notifyListeners();
    } catch (e) {
      _questionDetails[attemptId] = [];
      notifyListeners();
    }
  }

  List<QuestionDetail> _processQuestionDetails(List<dynamic> questions, dynamic answers) {
    final Map<String, String?> answerMap = {};

    if (answers is List) {
      for (final ans in answers) {
        if (ans == null) continue;
        final qid = ans['questionId']?.toString() ??
            ans['question_id']?.toString() ??
            ans['id']?.toString();
        final raw = _normalizeAnswerValue(
          ans['selectedOption'] ??
              ans['selected_option'] ??
              ans['user_answer'] ??
              ans['answer'],
        );
        if (qid != null && qid.isNotEmpty) {
          answerMap[qid] = raw;
        }
      }
    } else if (answers is Map) {
      answers.forEach((key, value) {
        final raw = _normalizeAnswerValue(value);
        answerMap[key.toString()] = raw;
      });
    }

    final List<QuestionDetail> details = [];

    for (var q in questions) {
      try {
        final qid = q['id']?.toString() ?? q['question_id']?.toString() ?? '';
        final userAnswerRaw = answerMap[qid];
        String? resolvedUserAnswer = _resolveAnswer(userAnswerRaw, q);
        String correctAnswerText = _resolveCorrectAnswer(q);
        final options = _getOptions(q);
        final isCorrect = _checkIfCorrect(resolvedUserAnswer, correctAnswerText);

        details.add(QuestionDetail(
          id: qid,
          question: q['question_text']?.toString() ?? q['question']?.toString() ?? '',
          options: options,
          correctAnswer: correctAnswerText,
          userAnswer: resolvedUserAnswer,
          isCorrect: isCorrect,
          explanation: q['explanation']?.toString() ?? '',
        ));
      } catch (e) {
        continue;
      }
    }

    return details;
  }

  String? _normalizeAnswerValue(dynamic val) {
    if (val == null) return null;
    if (val is String) return val.trim();
    if (val is Map<String, dynamic>) {
      return val['selectedOption']?.toString() ??
          val['selected_option']?.toString() ??
          val['user_answer']?.toString() ??
          val['answer']?.toString() ??
          val['value']?.toString();
    }
    return val.toString().trim();
  }

  String? _resolveAnswer(String? rawAnswer, Map<String, dynamic> question) {
    if (rawAnswer == null) return null;

    final trimmed = rawAnswer.trim().toUpperCase();
    if (RegExp(r'^[A-D]$').hasMatch(trimmed)) {
      final mapping = {
        'A': question['option_a']?.toString() ?? question['options']?['A']?.toString() ?? '',
        'B': question['option_b']?.toString() ?? question['options']?['B']?.toString() ?? '',
        'C': question['option_c']?.toString() ?? question['options']?['C']?.toString() ?? '',
        'D': question['option_d']?.toString() ?? question['options']?['D']?.toString() ?? '',
      };
      return mapping[trimmed] ?? trimmed;
    }
    return trimmed;
  }

  String _resolveCorrectAnswer(Map<String, dynamic> question) {
    String correctAnswer = (question['correct_answer']?.toString() ?? '').trim().toUpperCase();

    if (RegExp(r'^[A-D]$').hasMatch(correctAnswer)) {
      final mapping = {
        'A': question['option_a']?.toString() ?? question['options']?['A']?.toString() ?? '',
        'B': question['option_b']?.toString() ?? question['options']?['B']?.toString() ?? '',
        'C': question['option_c']?.toString() ?? question['options']?['C']?.toString() ?? '',
        'D': question['option_d']?.toString() ?? question['options']?['D']?.toString() ?? '',
      };
      return mapping[correctAnswer] ?? correctAnswer;
    }
    return correctAnswer;
  }

  List<String> _getOptions(Map<String, dynamic> question) {
    List<String> options = [];

    if (question['options'] is List && (question['options'] as List).isNotEmpty) {
      options = (question['options'] as List)
          .map((opt) => opt?.toString() ?? '')
          .where((opt) => opt.isNotEmpty)
          .toList();
    } else {
      options = [
        question['option_a']?.toString() ?? '',
        question['option_b']?.toString() ?? '',
        question['option_c']?.toString() ?? '',
        question['option_d']?.toString() ?? '',
      ].where((opt) => opt.isNotEmpty).toList();
    }

    return options;
  }

  bool _checkIfCorrect(String? userAnswer, String correctAnswer) {
    if (userAnswer == null) return false;
    final userLower = userAnswer.trim().toLowerCase();
    final correctLower = correctAnswer.trim().toLowerCase();
    return userLower == correctLower;
  }

  String formatTime(int seconds) {
    final hours = (seconds / 3600).floor();
    final remainingAfterHours = seconds % 3600;
    final minutes = (remainingAfterHours / 60).floor();
    final remainingSeconds = remainingAfterHours % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${remainingSeconds}s';
    }

    // Show minutes with decimal places for times less than 1 hour
    return '${(seconds / 60).toStringAsFixed(2)}m';
  }

  Color getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  Color getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'basic':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getScoreIcon(double score) {
    if (score >= 90) return Icons.emoji_events;
    if (score >= 80) return Icons.star;
    if (score >= 60) return Icons.flag;
    return Icons.flag;
  }
}











// this final correct and working code
//import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:shimmer/shimmer.dart';
// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../models/QuestionDetail.dart';
// import '../models/TestAttempt.dart';
//
// class ProgressProvider with ChangeNotifier {
//   List<TestAttempt> _attempts = [];
//   Map<String, List<QuestionDetail>> _questionDetails = {};
//   Set<String> _expandedAttempts = {};
//   bool _loading = true;
//   String _errorMessage = '';
//
//   // Stats
//   int _totalTests = 0;
//   double _avgScore = 0;
//   double _bestScore = 0;
//   int _totalTimeSpent = 0;
//
//   List<TestAttempt> get attempts => _attempts;
//   bool get loading => _loading;
//   String get errorMessage => _errorMessage;
//   int get totalTests => _totalTests;
//   double get avgScore => _avgScore;
//   double get bestScore => _bestScore;
//   int get totalTimeSpent => _totalTimeSpent;
//
//   bool isExpanded(String attemptId) => _expandedAttempts.contains(attemptId);
//   List<QuestionDetail>? getQuestionDetails(String attemptId) => _questionDetails[attemptId];
//
//   ProgressProvider() {
//     _fetchTestAttempts();
//   }
//
//   Future<void> refreshData() async {
//     _loading = true;
//     _errorMessage = '';
//     notifyListeners();
//     await _fetchTestAttempts();
//   }
//
//   Future<void> _fetchTestAttempts() async {
//     try {
//       final user = Supabase.instance.client.auth.currentUser;
//       if (user == null) {
//         _loading = false;
//         notifyListeners();
//         return;
//       }
//
//       final response = await Supabase.instance.client
//           .from('test_attempts')
//           .select()
//           .eq('user_id', user.id)
//           .order('created_at', ascending: false);
//
//       if (response is List) {
//         final topicIds = response.map((attempt) => attempt['topic_id'] as String).toSet().toList();
//         final Map<String, String> topicNameMap = {};
//
//         if (topicIds.isNotEmpty) {
//           final topicsResponse = await Supabase.instance.client
//               .from('topics')
//               .select('id, name')
//               .inFilter('id', topicIds);
//
//           if (topicsResponse is List) {
//             for (var topic in topicsResponse) {
//               topicNameMap[topic['id'] as String] = topic['name'] as String;
//             }
//           }
//         }
//
//         final List<TestAttempt> attempts = response.map((item) {
//           final topicId = item['topic_id'] as String;
//           final topicName = topicNameMap[topicId] ?? 'Unknown Topic';
//
//           return TestAttempt(
//             id: item['id'] as String,
//             topicId: topicId,
//             difficulty: item['difficulty'] as String,
//             score: (item['score'] as num).toInt(),
//             totalQuestions: (item['total_questions'] as num).toInt(),
//             timeTakenSeconds: (item['time_taken_seconds'] as num).toInt(),
//             createdAt: DateTime.parse(item['created_at'] as String),
//             topicName: topicName,
//           );
//         }).toList();
//
//         _attempts = attempts;
//         _calculateStats(attempts);
//       } else {
//         _errorMessage = 'Unexpected response format from server';
//       }
//
//       _loading = false;
//       notifyListeners();
//     } catch (e) {
//       _errorMessage = 'Failed to fetch test attempts: $e';
//       _loading = false;
//       notifyListeners();
//     }
//   }
//
//   void _calculateStats(List<TestAttempt> attempts) {
//     if (attempts.isEmpty) {
//       _totalTests = 0;
//       _avgScore = 0;
//       _bestScore = 0;
//       _totalTimeSpent = 0;
//       return;
//     }
//
//     _totalTests = attempts.length;
//     _totalTimeSpent = attempts.fold(0, (int sum, attempt) => sum + attempt.timeTakenSeconds);
//
//     final double totalPercentage = attempts.fold(0.0, (double sum, attempt) {
//       return sum + ((attempt.score / attempt.totalQuestions) * 100.0);
//     });
//
//     _avgScore = totalPercentage / (attempts.length*10);
//
//     _bestScore = attempts.fold(0.0, (double max, attempt) {
//       final double percentage = (attempt.score /100) * 100.0;
//       return percentage > max ? percentage : max;
//     });
//   }
//
//   Future<void> toggleAttemptExpansion(String attemptId) async {
//     if (_expandedAttempts.contains(attemptId)) {
//       _expandedAttempts.remove(attemptId);
//     } else {
//       _expandedAttempts.add(attemptId);
//       await _fetchQuestionDetails(attemptId);
//     }
//     notifyListeners();
//   }
//
//   Future<void> _fetchQuestionDetails(String attemptId) async {
//     try {
//       final user = Supabase.instance.client.auth.currentUser;
//       if (user == null) return;
//
//       final response = await Supabase.instance.client
//           .from('test_attempts')
//           .select('questions_data, answers_data')
//           .eq('id', attemptId)
//           .single();
//
//       if (response is Map<String, dynamic>) {
//         List<dynamic> questions = [];
//         dynamic answers;
//
//         // Parse questions_data
//         if (response['questions_data'] is String) {
//           try {
//             questions = json.decode(response['questions_data']);
//           } catch (e) {
//             questions = [];
//           }
//         } else if (response['questions_data'] is List) {
//           questions = response['questions_data'];
//         } else {
//           questions = [];
//         }
//
//         // Parse answers_data
//         if (response['answers_data'] is String) {
//           try {
//             answers = json.decode(response['answers_data']);
//           } catch (e) {
//             answers = [];
//           }
//         } else if (response['answers_data'] is List) {
//           answers = response['answers_data'];
//         } else if (response['answers_data'] is Map) {
//           answers = response['answers_data'];
//         } else {
//           answers = [];
//         }
//
//         final List<QuestionDetail> processedDetails = _processQuestionDetails(questions, answers);
//         _questionDetails[attemptId] = processedDetails;
//       } else {
//         _questionDetails[attemptId] = [];
//       }
//
//       notifyListeners();
//     } catch (e) {
//       _questionDetails[attemptId] = [];
//       notifyListeners();
//     }
//   }
//
//   List<QuestionDetail> _processQuestionDetails(List<dynamic> questions, dynamic answers) {
//     final Map<String, String?> answerMap = {};
//
//     // Create answer map
//     if (answers is List) {
//       for (final ans in answers) {
//         if (ans == null) continue;
//         final qid = ans['questionId']?.toString() ??
//             ans['question_id']?.toString() ??
//             ans['id']?.toString();
//         final raw = _normalizeAnswerValue(
//             ans['selectedOption'] ??
//                 ans['selected_option'] ??
//                 ans['user_answer'] ??
//                 ans['answer']
//         );
//         if (qid != null && qid.isNotEmpty) {
//           answerMap[qid] = raw;
//         }
//       }
//     } else if (answers is Map) {
//       answers.forEach((key, value) {
//         final raw = _normalizeAnswerValue(value);
//         answerMap[key.toString()] = raw;
//       });
//     }
//
//     // Process each question
//     final List<QuestionDetail> details = [];
//
//     for (var q in questions) {
//       try {
//         final qid = q['id']?.toString() ?? q['question_id']?.toString() ?? '';
//         final userAnswerRaw = answerMap[qid];
//         String? resolvedUserAnswer = _resolveAnswer(userAnswerRaw, q);
//         String correctAnswerText = _resolveCorrectAnswer(q);
//         final options = _getOptions(q);
//         final isCorrect = _checkIfCorrect(resolvedUserAnswer, correctAnswerText);
//
//         details.add(QuestionDetail(
//           id: qid,
//           question: q['question_text']?.toString() ?? q['question']?.toString() ?? '',
//           options: options,
//           correctAnswer: correctAnswerText,
//           userAnswer: resolvedUserAnswer,
//           isCorrect: isCorrect,
//           explanation: q['explanation']?.toString() ?? '',
//         ));
//       } catch (e) {
//         // Skip questions that cause errors
//         continue;
//       }
//     }
//
//     return details;
//   }
//
//   String? _normalizeAnswerValue(dynamic val) {
//     if (val == null) return null;
//     if (val is String) return val.trim();
//     if (val is Map<String, dynamic>) {
//       return val['selectedOption']?.toString() ??
//           val['selected_option']?.toString() ??
//           val['user_answer']?.toString() ??
//           val['answer']?.toString() ??
//           val['value']?.toString();
//     }
//     return val.toString().trim();
//   }
//
//   String? _resolveAnswer(String? rawAnswer, Map<String, dynamic> question) {
//     if (rawAnswer == null) return null;
//
//     final trimmed = rawAnswer.trim().toUpperCase();
//     if (RegExp(r'^[A-D]$').hasMatch(trimmed)) {
//       final mapping = {
//         'A': question['option_a']?.toString() ?? question['options']?['A']?.toString() ?? '',
//         'B': question['option_b']?.toString() ?? question['options']?['B']?.toString() ?? '',
//         'C': question['option_c']?.toString() ?? question['options']?['C']?.toString() ?? '',
//         'D': question['option_d']?.toString() ?? question['options']?['D']?.toString() ?? '',
//       };
//       return mapping[trimmed] ?? trimmed;
//     }
//     return trimmed;
//   }
//
//   String _resolveCorrectAnswer(Map<String, dynamic> question) {
//     String correctAnswer = (question['correct_answer']?.toString() ?? '').trim().toUpperCase();
//
//     if (RegExp(r'^[A-D]$').hasMatch(correctAnswer)) {
//       final mapping = {
//         'A': question['option_a']?.toString() ?? question['options']?['A']?.toString() ?? '',
//         'B': question['option_b']?.toString() ?? question['options']?['B']?.toString() ?? '',
//         'C': question['option_c']?.toString() ?? question['options']?['C']?.toString() ?? '',
//         'D': question['option_d']?.toString() ?? question['options']?['D']?.toString() ?? '',
//       };
//       return mapping[correctAnswer] ?? correctAnswer;
//     }
//     return correctAnswer;
//   }
//
//   List<String> _getOptions(Map<String, dynamic> question) {
//     List<String> options = [];
//
//     if (question['options'] is List && (question['options'] as List).isNotEmpty) {
//       options = (question['options'] as List)
//           .map((opt) => opt?.toString() ?? '')
//           .where((opt) => opt.isNotEmpty)
//           .toList();
//     } else {
//       options = [
//         question['option_a']?.toString() ?? '',
//         question['option_b']?.toString() ?? '',
//         question['option_c']?.toString() ?? '',
//         question['option_d']?.toString() ?? '',
//       ].where((opt) => opt.isNotEmpty).toList();
//     }
//
//     return options;
//   }
//
//   bool _checkIfCorrect(String? userAnswer, String correctAnswer) {
//     if (userAnswer == null) return false;
//     final userLower = userAnswer.trim().toLowerCase();
//     final correctLower = correctAnswer.trim().toLowerCase();
//     return userLower == correctLower;
//   }
//
//   String formatTime(int seconds) {
//     final hours = (seconds / 3600).floor();
//     final minutes = ((seconds % 3600) / 60).floor();
//
//     if (hours > 0) {
//       return '${hours}h ${minutes}m';
//     }
//     return '${minutes}m';
//   }
//
//   Color getScoreColor(double score) {
//     if (score >= 80) return Colors.green;
//     if (score >= 60) return Colors.orange;
//     return Colors.red;
//   }
//
//   Color getDifficultyColor(String difficulty) {
//     switch (difficulty.toLowerCase()) {
//       case 'basic': return Colors.green;
//       case 'intermediate': return Colors.orange;
//       case 'advanced': return Colors.red;
//       default: return Colors.grey;
//     }
//   }
//
//   IconData getScoreIcon(double score) {
//     if (score >= 90) return Icons.emoji_events;
//     if (score >= 80) return Icons.star;
//     if (score >= 60) return Icons.flag;
//     return Icons.flag;
//   }
// }