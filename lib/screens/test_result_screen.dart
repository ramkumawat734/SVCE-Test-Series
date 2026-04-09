import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/question_model.dart';
import '../models/answer_model.dart';
import '../models/test_result_model.dart';
import '../provider/auth_provider.dart';

class TestResultScreen extends StatefulWidget {
  const TestResultScreen({Key? key}) : super(key: key);

  @override
  State<TestResultScreen> createState() => _TestResultScreenState();
}

class _TestResultScreenState extends State<TestResultScreen> {
  TestResult? _resultData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadResultData();
    });
  }

  void _loadResultData() {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      setState(() {
        _resultData = TestResult(
          questions: List<Question>.from(args['questions']),
          answers: List<Answer>.from(args['answers']),
          score: args['score'],
          timeSpentInSeconds: args['timeSpentInSeconds'],
          topicId: args['topicId'],
          difficulty: args['difficulty'] ?? 'medium',
        );
        _loading = false;
      });

      _saveTestAttempt();
    } else {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _saveTestAttempt() async {
    if (_resultData == null) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    if (user == null) return;

    try {
      await Supabase.instance.client.from('test_attempts').insert({
        'user_id': user.id,
        'topic_id': _resultData!.topicId,
        'difficulty': _resultData!.difficulty,
        'score': _resultData!.score,
        'total_questions': _resultData!.questions.length,
        'time_taken_seconds': _resultData!.timeSpentInSeconds,
        'questions_data': _resultData!.questions.map((q) => q.toJson()).toList(),
        'answers_data': _resultData!.answers.map((a) => a.toJson()).toList(),
      });
    } catch (error) {
      print('Error saving test attempt: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test completed but could not save to progress history'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  String _formatTime(int seconds) {
    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final remainingSeconds = seconds % 60;

    if (hours > 0) {
      return '$hours h $minutes m $remainingSeconds s';
    } else if (minutes > 0) {
      return '$minutes m $remainingSeconds s';
    } else {
      return '$remainingSeconds s';
    }
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  Color _getScoreBgColor(int score) {
    if (score >= 80) return Colors.green.shade100;
    if (score >= 60) return Colors.orange.shade100;
    return Colors.red.shade100;
  }

  String _getScoreMessage(int score) {
    if (score >= 90) return "Outstanding Performance! 🎉";
    if (score >= 80) return "Excellent Work! 👏";
    if (score >= 70) return "Good Job! 👍";
    if (score >= 60) return "Keep Practicing! 💪";
    return "Need More Practice! 📚";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_resultData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Test Result')),
        body: Center(
          child: Text(
            'No Test Results Found',
            style: TextStyle(fontSize: isSmallScreen ? 18 : 20, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    final result = _resultData!;
    final correctAnswers = result.answers.where((answer) {
      final question = result.questions.firstWhere(
            (q) => q.id == answer.questionId,
        orElse: () => Question(id: '', questionText: '', optionA: '', optionB: '', optionC: '', optionD: '', correctAnswer: '', explanation: '', timeLimitMinutes: 0, topicId: '', difficultyLevel: ''),
      );
      return question.correctAnswer.toLowerCase() == answer.selectedOption.toLowerCase();
    }).length;

    final incorrectAnswers = result.answers.where((answer) {
      final question = result.questions.firstWhere(
            (q) => q.id == answer.questionId,
        orElse: () => Question(id: '', questionText: '', optionA: '', optionB: '', optionC: '', optionD: '', correctAnswer: '', explanation: '', timeLimitMinutes: 0, topicId: '', difficultyLevel: ''),
      );
      return question.correctAnswer.toLowerCase() != answer.selectedOption.toLowerCase();
    }).length;

    final unanswered = result.questions.length - result.answers.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Results'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: true, // ✅ Hides default back button
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Score Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events, size: isSmallScreen ? 48 : 64, color: Colors.amber),
                    SizedBox(height: isSmallScreen ? 12 : 16),
                    Text(
                      'Test Completed!',
                      style: TextStyle(fontSize: isSmallScreen ? 22 : 28, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
                    ),
                    SizedBox(height: isSmallScreen ? 6 : 8),
                    Text(
                      _getScoreMessage(result.score),
                      style: TextStyle(fontSize: isSmallScreen ? 14 : 16, color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isSmallScreen ? 16 : 20),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 16 : 24, vertical: isSmallScreen ? 8 : 12),
                      decoration: BoxDecoration(color: _getScoreBgColor(result.score), borderRadius: BorderRadius.circular(25)),
                      child: Text(
                        'Your Score: ${result.score}%',
                        style: TextStyle(fontSize: isSmallScreen ? 18 : 20, fontWeight: FontWeight.bold, color: _getScoreColor(result.score)),
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 16 : 24),

                    // ✅ Statistics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: isSmallScreen ? 12 : 16,
                      mainAxisSpacing: isSmallScreen ? 12 : 16,
                      childAspectRatio: isSmallScreen ? 1.3 : 1.5,
                      children: [
                        _buildStatCard(Icons.check_circle, Colors.green, correctAnswers.toString(), 'Correct', isSmallScreen),
                        _buildStatCard(Icons.cancel, Colors.red, incorrectAnswers.toString(), 'Incorrect', isSmallScreen),
                        _buildStatCard(Icons.timer, Colors.blue, _formatTime(result.timeSpentInSeconds), 'Time Spent', isSmallScreen),
                        _buildStatCard(Icons.help_outline, Colors.grey, unanswered.toString(), 'Unanswered', isSmallScreen),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: isSmallScreen ? 16 : 24),

            // Retake Test Button Only
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(
                  context,
                  '/test',
                  arguments: {'topicId': result.topicId, 'difficulty': result.difficulty},
                );
              },
              icon: Icon(Icons.refresh, size: isSmallScreen ? 18 : 20),
              label: Text('Retake Test'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            SizedBox(height: isSmallScreen ? 16 : 24),

            // Detailed Results Header
            Text(
              'Detailed Results',
              style: TextStyle(fontSize: isSmallScreen ? 20 : 22, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isSmallScreen ? 12 : 16),

            // Questions List
            ...result.questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              final userAnswer = result.answers.firstWhere(
                      (a) => a.questionId == question.id,
                  orElse: () => Answer(questionId: '', selectedOption: '')
              );
              final isCorrect = userAnswer.selectedOption.isNotEmpty && question.correctAnswer.toLowerCase() == userAnswer.selectedOption.toLowerCase();
              final isAnswered = userAnswer.selectedOption.isNotEmpty;

              return _buildQuestionCard(question, index, isCorrect, isAnswered, userAnswer, isSmallScreen);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(IconData icon, Color color, String value, String label, bool isSmallScreen) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: isSmallScreen ? 24 : 28, color: color),
            SizedBox(height: isSmallScreen ? 4 : 6),
            Text(value, style: TextStyle(fontSize: isSmallScreen ? 16 : 18, fontWeight: FontWeight.bold, color: color)),
            SizedBox(height: isSmallScreen ? 2 : 4),
            Text(label, style: TextStyle(fontSize: isSmallScreen ? 10 : 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(Question question, int index, bool isCorrect, bool isAnswered, Answer userAnswer, bool isSmallScreen) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: !isAnswered ? Colors.grey.shade300 : isCorrect ? Colors.green.shade300 : Colors.red.shade300,
          width: 2,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Question ${index + 1}', style: TextStyle(fontSize: isSmallScreen ? 16 : 18, fontWeight: FontWeight.bold)),
            SizedBox(height: isSmallScreen ? 8 : 12),
            Text(question.questionText, style: TextStyle(fontSize: isSmallScreen ? 14 : 16)),
            SizedBox(height: isSmallScreen ? 12 : 16),
            if (isAnswered)
              Text('Your Answer: ${userAnswer.selectedOption.toUpperCase()}', style: TextStyle(fontSize: isSmallScreen ? 14 : 16, fontWeight: FontWeight.bold, color: isCorrect ? Colors.green : Colors.red)),
            if (isAnswered) SizedBox(height: isSmallScreen ? 8 : 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: isSmallScreen ? 2.5 : 3,
              children: [
                _buildOptionTile('A', question.optionA, question, userAnswer, isSmallScreen),
                _buildOptionTile('B', question.optionB, question, userAnswer, isSmallScreen),
                _buildOptionTile('C', question.optionC, question, userAnswer, isSmallScreen),
                _buildOptionTile('D', question.optionD, question, userAnswer, isSmallScreen),
              ],
            ),
            if (question.explanation.isNotEmpty) ...[
              SizedBox(height: isSmallScreen ? 12 : 16),
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Explanation:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800, fontSize: isSmallScreen ? 14 : 16)),
                    SizedBox(height: 4),
                    Text(question.explanation, style: TextStyle(color: Colors.blue.shade700, fontSize: isSmallScreen ? 12 : 14)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(String option, String text, Question question, Answer userAnswer, bool isSmallScreen) {
    final isCorrectAnswer = question.correctAnswer.toLowerCase() == option.toLowerCase();
    final isUserChoice = userAnswer.selectedOption.toLowerCase() == option.toLowerCase();

    return Container(
      decoration: BoxDecoration(
        color: isCorrectAnswer
            ? Colors.green.shade50
            : isUserChoice
            ? Colors.red.shade50
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCorrectAnswer
              ? Colors.green.shade300
              : isUserChoice
              ? Colors.red.shade300
              : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
      child: Row(
        children: [
          Container(
            width: isSmallScreen ? 18 : 20,
            height: isSmallScreen ? 18 : 20,
            decoration: BoxDecoration(
              color: isCorrectAnswer
                  ? Colors.green
                  : isUserChoice
                  ? Colors.red
                  : Colors.grey.shade400,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(option, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isSmallScreen ? 9 : 10)),
            ),
          ),
          SizedBox(width: isSmallScreen ? 6 : 8),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: isSmallScreen ? 12 : 14, color: isCorrectAnswer ? Colors.green.shade800 : isUserChoice ? Colors.red.shade800 : Colors.grey.shade800), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          if (isCorrectAnswer) Icon(Icons.check, color: Colors.green, size: isSmallScreen ? 12 : 14),
          if (isUserChoice && !isCorrectAnswer) Icon(Icons.close, color: Colors.red, size: isSmallScreen ? 12 : 14),
        ],
      ),
    );
  }
}















// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../models/question_model.dart';
// import '../models/answer_model.dart';
// import '../models/test_result_model.dart';
// import '../provider/auth_provider.dart';
//
// class TestResultScreen extends StatefulWidget {
//   const TestResultScreen({Key? key}) : super(key: key);
//
//   @override
//   State<TestResultScreen> createState() => _TestResultScreenState();
// }
//
// class _TestResultScreenState extends State<TestResultScreen> {
//   TestResult? _resultData;
//   bool _loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadResultData();
//     });
//   }
//
//   void _loadResultData() {
//     final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
//
//     if (args != null) {
//       setState(() {
//         _resultData = TestResult(
//           questions: List<Question>.from(args['questions']),
//           answers: List<Answer>.from(args['answers']),
//           score: args['score'],
//           timeSpentInSeconds: args['timeSpentInSeconds'],
//           topicId: args['topicId'],
//           difficulty: args['difficulty'] ?? 'medium',
//         );
//         _loading = false;
//       });
//
//       _saveTestAttempt();
//     } else {
//       setState(() {
//         _loading = false;
//       });
//     }
//   }
//
//   Future<void> _saveTestAttempt() async {
//     if (_resultData == null) return;
//
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     final user = authProvider.user;
//
//     if (user == null) return;
//
//     try {
//       await Supabase.instance.client.from('test_attempts').insert({
//         'user_id': user.id,
//         'topic_id': _resultData!.topicId,
//         'difficulty': _resultData!.difficulty,
//         'score': _resultData!.score,
//         'total_questions': _resultData!.questions.length,
//         'time_taken_seconds': _resultData!.timeSpentInSeconds,
//         'questions_data': _resultData!.questions.map((q) => q.toJson()).toList(),
//         'answers_data': _resultData!.answers.map((a) => a.toJson()).toList(),
//       });
//     } catch (error) {
//       print('Error saving test attempt: $error');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Test completed but could not save to progress history'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//     }
//   }
//
//   String _formatTime(int seconds) {
//     final hours = (seconds / 3600).floor();
//     final minutes = ((seconds % 3600) / 60).floor();
//     final remainingSeconds = seconds % 60;
//
//     if (hours > 0) {
//       return '$hours hour${hours > 1 ? 's' : ''} $minutes minute${minutes > 1 ? 's' : ''} $remainingSeconds second${remainingSeconds > 1 ? 's' : ''}';
//     } else if (minutes > 0) {
//       return '$minutes minute${minutes > 1 ? 's' : ''} $remainingSeconds second${remainingSeconds > 1 ? 's' : ''}';
//     } else {
//       return '$remainingSeconds second${remainingSeconds > 1 ? 's' : ''}';
//     }
//   }
//
//   Color _getScoreColor(int score) {
//     if (score >= 80) return Colors.green;
//     if (score >= 60) return Colors.orange;
//     return Colors.red;
//   }
//
//   Color _getScoreBgColor(int score) {
//     if (score >= 80) return Colors.green.shade100;
//     if (score >= 60) return Colors.orange.shade100;
//     return Colors.red.shade100;
//   }
//
//   String _getScoreMessage(int score) {
//     if (score >= 90) return "Outstanding Performance! 🎉";
//     if (score >= 80) return "Excellent Work! 👏";
//     if (score >= 70) return "Good Job! 👍";
//     if (score >= 60) return "Keep Practicing! 💪";
//     return "Need More Practice! 📚";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 600;
//
//     if (_loading) {
//       return Scaffold(
//         body: Center(
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     if (_resultData == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: Text('Test Result'),
//         ),
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 'No Test Results Found',
//                 style: TextStyle(fontSize: isSmallScreen ? 18 : 20, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text('Back to Test Series'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     final result = _resultData!;
//     final correctAnswers = result.answers.where((answer) {
//       final question = result.questions.firstWhere(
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
//       return question.correctAnswer.toLowerCase() == answer.selectedOption.toLowerCase();
//     }).length;
//
//     final incorrectAnswers = result.answers.where((answer) {
//       final question = result.questions.firstWhere(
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
//       return question.correctAnswer.toLowerCase() != answer.selectedOption.toLowerCase();
//     }).length;
//
//     final unanswered = result.questions.length - result.answers.length;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Test Results'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
//         child: Column(
//           children: [
//             // Score Summary Card
//             Card(
//               elevation: 4,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Padding(
//                 padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
//                 child: Column(
//                   children: [
//                     Icon(
//                       Icons.emoji_events,
//                       size: isSmallScreen ? 48 : 64,
//                       color: Colors.amber,
//                     ),
//                     SizedBox(height: isSmallScreen ? 12 : 16),
//                     Text(
//                       'Test Completed!',
//                       style: TextStyle(
//                         fontSize: isSmallScreen ? 22 : 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.blue.shade800,
//                       ),
//                     ),
//                     SizedBox(height: isSmallScreen ? 6 : 8),
//                     Text(
//                       _getScoreMessage(result.score),
//                       style: TextStyle(
//                         fontSize: isSmallScreen ? 14 : 16,
//                         color: Colors.grey.shade600,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     SizedBox(height: isSmallScreen ? 16 : 20),
//                     Container(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: isSmallScreen ? 16 : 24,
//                         vertical: isSmallScreen ? 8 : 12,
//                       ),
//                       decoration: BoxDecoration(
//                         color: _getScoreBgColor(result.score),
//                         borderRadius: BorderRadius.circular(25),
//                       ),
//                       child: Text(
//                         'Your Score: ${result.score}%',
//                         style: TextStyle(
//                           fontSize: isSmallScreen ? 18 : 20,
//                           fontWeight: FontWeight.bold,
//                           color: _getScoreColor(result.score),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: isSmallScreen ? 16 : 24),
//
//                     // Statistics Grid
//                     Container(
//                       height: isSmallScreen ? 180 : 200,
//                       child: GridView.count(
//                         shrinkWrap: true,
//                         physics: NeverScrollableScrollPhysics(),
//                         crossAxisCount: 2,
//                         crossAxisSpacing: isSmallScreen ? 12 : 16,
//                         mainAxisSpacing: isSmallScreen ? 12 : 16,
//                         childAspectRatio: isSmallScreen ? 1.3 : 1.5,
//                         children: [
//                           _buildStatCard(
//                             icon: Icons.check_circle,
//                             color: Colors.green,
//                             value: correctAnswers.toString(),
//                             label: 'Correct',
//                             isSmallScreen: isSmallScreen,
//                           ),
//                           _buildStatCard(
//                             icon: Icons.cancel,
//                             color: Colors.red,
//                             value: incorrectAnswers.toString(),
//                             label: 'Incorrect',
//                             isSmallScreen: isSmallScreen,
//                           ),
//                           _buildStatCard(
//                             icon: Icons.timer,
//                             color: Colors.blue,
//                             value: _formatTime(result.timeSpentInSeconds),
//                             label: 'Time Spent',
//                             isSmallScreen: isSmallScreen,
//                           ),
//                           _buildStatCard(
//                             icon: Icons.help_outline,
//                             color: Colors.grey,
//                             value: unanswered.toString(),
//                             label: 'Unanswered',
//                             isSmallScreen: isSmallScreen,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(height: isSmallScreen ? 16 : 20),
//
//             // Action Buttons
//             Wrap(
//               alignment: WrapAlignment.center,
//               spacing: isSmallScreen ? 8 : 16,
//               runSpacing: isSmallScreen ? 8 : 0,
//               children: [
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pushReplacementNamed(
//                       context,
//                       '/test',
//                       arguments: {
//                         'topicId': result.topicId,
//                         'difficulty': result.difficulty,
//                       },
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(
//                       horizontal: isSmallScreen ? 16 : 20,
//                       vertical: isSmallScreen ? 10 : 12,
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.refresh, size: isSmallScreen ? 18 : 20),
//                       SizedBox(width: isSmallScreen ? 4 : 8),
//                       Text('Retake Test'),
//                     ],
//                   ),
//                 ),
//                 OutlinedButton(
//                   onPressed: () {
//                     Navigator.pushReplacementNamed(context, '/test-series');
//                   },
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.home, size: isSmallScreen ? 18 : 20),
//                       SizedBox(width: isSmallScreen ? 4 : 8),
//                       Text('Back to Tests'),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: isSmallScreen ? 16 : 24),
//
//             // Detailed Results
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 0),
//               child: Text(
//                 'Detailed Results',
//                 style: TextStyle(
//                   fontSize: isSmallScreen ? 20 : 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.blue.shade800,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             SizedBox(height: isSmallScreen ? 12 : 16),
//
//             // Questions List
//             ...result.questions.asMap().entries.map((entry) {
//               final index = entry.key;
//               final question = entry.value;
//               final userAnswer = result.answers.firstWhere(
//                     (a) => a.questionId == question.id,
//                 orElse: () => Answer(questionId: '', selectedOption: ''),
//               );
//
//               final isCorrect = userAnswer.selectedOption.isNotEmpty &&
//                   question.correctAnswer.toLowerCase() == userAnswer.selectedOption.toLowerCase();
//               final isAnswered = userAnswer.selectedOption.isNotEmpty;
//
//               return _buildQuestionCard(
//                 question: question,
//                 index: index,
//                 isCorrect: isCorrect,
//                 isAnswered: isAnswered,
//                 userAnswer: userAnswer,
//                 isSmallScreen: isSmallScreen,
//               );
//             }).toList(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatCard({
//     required IconData icon,
//     required Color color,
//     required String value,
//     required String label,
//     required bool isSmallScreen,
//   }) {
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.only(bottom: 10),
//       child: Padding(
//         padding: EdgeInsets.only(top: 5),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: isSmallScreen ? 24 : 28, color: color),
//             SizedBox(height: isSmallScreen ? 4 : 6),
//             Text(
//               value,
//               style: TextStyle(
//                 fontSize: isSmallScreen ? 16 : 18,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             SizedBox(height: isSmallScreen ? 2 : 4),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: isSmallScreen ? 10 : 11,
//                 color: Colors.grey.shade600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuestionCard({
//     required Question question,
//     required int index,
//     required bool isCorrect,
//     required bool isAnswered,
//     required Answer userAnswer,
//     required bool isSmallScreen,
//   }) {
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(
//           color: !isAnswered
//               ? Colors.grey.shade300
//               : isCorrect
//               ? Colors.green.shade300
//               : Colors.red.shade300,
//           width: 2,
//         ),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Flexible(
//                   child: Text(
//                     'Question ${index + 1}',
//                     style: TextStyle(
//                       fontSize: isSmallScreen ? 16 : 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 Chip(
//                   backgroundColor: !isAnswered
//                       ? Colors.grey.shade100
//                       : isCorrect
//                       ? Colors.green.shade100
//                       : Colors.red.shade100,
//                   label: Text(
//                     !isAnswered ? 'Not Answered' : isCorrect ? 'Correct' : 'Incorrect',
//                     style: TextStyle(
//                       color: !isAnswered
//                           ? Colors.grey.shade800
//                           : isCorrect
//                           ? Colors.green.shade800
//                           : Colors.red.shade800,
//                       fontSize: isSmallScreen ? 10 : 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: isSmallScreen ? 8 : 12),
//             Text(
//               question.questionText,
//               style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
//             ),
//             SizedBox(height: isSmallScreen ? 12 : 16),
//
//             // User's Answer
//             if (isAnswered) ...[
//               Text(
//                 'Your Answer: ${userAnswer.selectedOption.toUpperCase()}',
//                 style: TextStyle(
//                   fontSize: isSmallScreen ? 14 : 16,
//                   fontWeight: FontWeight.bold,
//                   color: isCorrect ? Colors.green : Colors.red,
//                 ),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               SizedBox(height: isSmallScreen ? 8 : 12),
//             ],
//
//             // Options Grid
//             GridView.count(
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               crossAxisCount: 2,
//               crossAxisSpacing: 8,
//               mainAxisSpacing: 8,
//               childAspectRatio: isSmallScreen ? 2.5 : 3,
//               children: [
//                 _buildOptionTile('A', question.optionA, question, userAnswer, isSmallScreen),
//                 _buildOptionTile('B', question.optionB, question, userAnswer, isSmallScreen),
//                 _buildOptionTile('C', question.optionC, question, userAnswer, isSmallScreen),
//                 _buildOptionTile('D', question.optionD, question, userAnswer, isSmallScreen),
//               ],
//             ),
//
//             if (question.explanation.isNotEmpty) ...[
//               SizedBox(height: isSmallScreen ? 12 : 16),
//               Container(
//                 padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
//                 decoration: BoxDecoration(
//                   color: Colors.blue.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.blue.shade200),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Explanation:',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.blue.shade800,
//                         fontSize: isSmallScreen ? 14 : 16,
//                       ),
//                     ),
//                     SizedBox(height: 4),
//                     Text(
//                       question.explanation,
//                       style: TextStyle(
//                         color: Colors.blue.shade700,
//                         fontSize: isSmallScreen ? 12 : 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOptionTile(String option, String text, Question question, Answer userAnswer, bool isSmallScreen) {
//     final isCorrectAnswer = question.correctAnswer.toLowerCase() == option.toLowerCase();
//     final isUserChoice = userAnswer.selectedOption == option;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: isCorrectAnswer
//             ? Colors.green.shade50
//             : isUserChoice
//             ? Colors.red.shade50
//             : Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(
//           color: isCorrectAnswer
//               ? Colors.green.shade300
//               : isUserChoice
//               ? Colors.red.shade300
//               : Colors.grey.shade300,
//           width: 1.5,
//         ),
//       ),
//       padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
//       child: Row(
//         children: [
//           Container(
//             width: isSmallScreen ? 18 : 20,
//             height: isSmallScreen ? 18 : 20,
//             decoration: BoxDecoration(
//               color: isCorrectAnswer
//                   ? Colors.green
//                   : isUserChoice
//                   ? Colors.red
//                   : Colors.grey.shade400,
//               shape: BoxShape.circle,
//             ),
//             child: Center(
//               child: Text(
//                 option,
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: isSmallScreen ? 9 : 10,
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(width: isSmallScreen ? 6 : 8),
//           Expanded(
//             child: Text(
//               text,
//               style: TextStyle(
//                 fontSize: isSmallScreen ? 12 : 14,
//                 color: isCorrectAnswer
//                     ? Colors.green.shade800
//                     : isUserChoice
//                     ? Colors.red.shade800
//                     : Colors.grey.shade800,
//               ),
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           if (isCorrectAnswer)
//             Icon(Icons.check, color: Colors.green, size: isSmallScreen ? 12 : 14),
//           if (isUserChoice && !isCorrectAnswer)
//             Icon(Icons.close, color: Colors.red, size: isSmallScreen ? 12 : 14),
//         ],
//       ),
//     );
//   }
// }