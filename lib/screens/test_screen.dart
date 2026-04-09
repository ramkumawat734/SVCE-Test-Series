// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:test_app/screens/test_result_screen.dart';
// import '../models/question_model.dart';
// import '../provider/auth_provider.dart';
// import '../provider/test_provider.dart';
//
// class TestScreen extends StatefulWidget {
//   final String topicId;
//
//   const TestScreen({
//     Key? key,
//     required this.topicId,
//   }) : super(key: key);
//
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_app/screens/test_result_screen.dart';
import '../models/question_model.dart';
import '../provider/auth_provider.dart';
import '../provider/test_provider.dart';

class TestScreen extends StatefulWidget {
  final String topicId;

  const TestScreen({
    Key? key,
    required this.topicId,
  }) : super(key: key);

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> with SingleTickerProviderStateMixin {
  late Timer _timer;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _overallTimeRemaining = 0;

  @override
  void initState() {
    super.initState();

    // Animation controller initialize
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _initializeTest();
  }

  @override
  void dispose() {
    _timer.cancel();
    _animationController.dispose();
    // TestProvider को reset करें
    final testProvider = Provider.of<TestProvider>(context, listen: false);
    testProvider.resetTest();
    super.dispose();
  }

  void _initializeTest() {
    final testProvider = Provider.of<TestProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Check authentication
    if (authProvider.user == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // पहले test को reset करें
    testProvider.resetTest();

    // Callback set करें for automatic submission
    testProvider.onTestComplete = () {
      _submitTest(testProvider);
    };

    // Fetch questions after a delay to avoid build conflict
    WidgetsBinding.instance.addPostFrameCallback((_) {
      testProvider.fetchQuestions(widget.topicId).then((_) {
        // Set timer based on number of questions
        if (testProvider.questions.isNotEmpty) {
          setState(() {
            _overallTimeRemaining = testProvider.questions.length == 10
                ? 20 * 60  // 20 minutes for 10 questions
                : testProvider.questions.length * 2 * 60;  // 2 minutes per question
          });
        }
      });
    });
  }

  void _startTimer() {
    // Start overall timer
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_overallTimeRemaining > 0) {
        setState(() {
          _overallTimeRemaining--;
        });
      } else {
        // Time's up, submit the test
        final testProvider = Provider.of<TestProvider>(context, listen: false);
        _submitTest(testProvider);
        _timer.cancel();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TestProvider>(
      builder: (context, testProvider, child) {
        if (testProvider.loading) {
          return _buildProfessionalLoadingScreen();
        }

        if (testProvider.questions.isEmpty) {
          return _buildNoQuestionsScreen();
        }

        if (!testProvider.testStarted) {
          return _buildStartScreen(testProvider);
        }

        return _buildTestScreen(testProvider);
      },
    );
  }

  Widget _buildProfessionalLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Logo/Brand
            FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.quiz,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 30),

            // Loading Text with Typing Animation Effect
            Column(
              children: [
                Text(
                  'Preparing Your Test',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue[800],
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Loading questions...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),

            SizedBox(height: 40),

            // Modern Progress Indicator
            Container(
              width: 200,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Stack(
                children: [
                  // Animated Progress Bar
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Container(
                        width: 200 * _animationController.value,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue, Colors.lightBlue],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Loading Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 500),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(
                        _animationController.value * 0.8 + 0.2,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              }),
            ),

            SizedBox(height: 30),

            // Additional Information
            Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[100]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.orange, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pro Tip: Read each question carefully before answering',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[800],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoQuestionsScreen() {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test Preparation'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Illustration
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_off,
                  size: 60,
                  color: Colors.blue,
                ),
              ),

              SizedBox(height: 24),

              // Title
              Text(
                'No Questions Available',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[800],
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 12),

              // Description
              Text(
                'We couldn\'t find any questions for this topic yet. '
                    'Our content team is working hard to add more questions.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 8),

              // Topic ID for reference
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  'Topic ID: ${widget.topicId}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: 'monospace',
                  ),
                ),
              ),

              SizedBox(height: 32),

              // Action Buttons
              Column(
                children: [
                  ElevatedButton(
                    onPressed: () => Provider.of<TestProvider>(context, listen: false).fetchQuestions(widget.topicId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Try Again'),
                  ),

                  SizedBox(height: 12),

                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: Text(
                      'Back to Topics',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStartScreen(TestProvider testProvider) {
    final totalMinutes = testProvider.questions.length == 10
        ? 20
        : testProvider.questions.length * 2;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.quiz,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 20),

                  Text(
                    'Ready to Start Your Test?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[800],
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 16),

                  Text(
                    'You have ${testProvider.questions.length} carefully selected questions to complete. '
                        'You have $totalMinutes minutes to complete the entire test.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 24),

                  // Tips List
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTipItem('Read each question carefully'),
                        _buildTipItem('Manage your time wisely ($totalMinutes minutes total)'),
                        _buildTipItem('Review your answers before submitting'),
                        _buildTipItem('You can navigate between questions'),
                      ],
                    ),
                  ),

                  SizedBox(height: 24),

                  // Start Button
                  ElevatedButton(
                    onPressed: () {
                      testProvider.startTest();
                      _startTimer();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Start Test',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.green),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestScreen(TestProvider testProvider) {
    if (testProvider.currentQuestionIndex >= testProvider.questions.length) {
      return Scaffold(
        body: Center(
          child: Text('Error: Question not found'),
        ),
      );
    }

    final currentQuestion = testProvider.questions[testProvider.currentQuestionIndex];
    final currentAnswer = testProvider.getCurrentAnswer();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Question ${testProvider.currentQuestionIndex + 1} of ${testProvider.questions.length}',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _overallTimeRemaining < 60
                  ? Colors.red.withOpacity(0.9)
                  : Colors.blue.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.timer, size: 22, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  _formatTime(_overallTimeRemaining),
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          if (testProvider.answers.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.green.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '${testProvider.answers.length}/${testProvider.questions.length} Questions Answered',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Q${testProvider.currentQuestionIndex + 1}: ${currentQuestion.questionText}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[900],
                            ),
                          ),
                          SizedBox(height: 20),
                          ..._buildOptions(testProvider, currentQuestion, currentAnswer),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // Navigation Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Previous Button
                      ElevatedButton(
                        onPressed: testProvider.currentQuestionIndex > 0
                            ? () {
                          testProvider.previousQuestion();
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back, size: 20),
                            SizedBox(width: 8),
                            Text('Previous'),
                          ],
                        ),
                      ),

                      // Next/Finish Button
                      ElevatedButton(
                        onPressed: () {
                          if (testProvider.currentQuestionIndex == testProvider.questions.length - 1) {
                            // Last question पर Finish Test button काम करेगा
                            _submitTest(testProvider);
                          } else {
                            testProvider.nextQuestion();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              testProvider.currentQuestionIndex == testProvider.questions.length - 1
                                  ? 'Finish Test'
                                  : 'Next',
                            ),
                            SizedBox(width: 8),
                            Icon(
                              testProvider.currentQuestionIndex == testProvider.questions.length - 1
                                  ? Icons.check_circle
                                  : Icons.arrow_forward,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Question Progress
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Question Progress',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[900],
                            ),
                          ),
                          SizedBox(height: 12),
                          _buildQuestionGrid(testProvider),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildLegendItem(Colors.green, 'Answered'),
                              SizedBox(width: 20),
                              _buildLegendItem(Colors.blue, 'Current'),
                              SizedBox(width: 20),
                              _buildLegendItem(Colors.grey, 'Upcoming'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionGrid(TestProvider testProvider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: testProvider.questions.length,
      itemBuilder: (context, index) {
        final isAnswered = testProvider.answers
            .any((a) => a.questionId == testProvider.questions[index].id);
        final isCurrent = index == testProvider.currentQuestionIndex;

        return GestureDetector(
          onTap: () {
            final provider = Provider.of<TestProvider>(context, listen: false);
            // Safety check before accessing question
            if (index < provider.questions.length) {
              provider.currentQuestionIndex = index;
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: isCurrent
                  ? Colors.blue
                  : isAnswered
                  ? Colors.green
                  : Colors.grey[100],
              border: Border.all(
                color: isCurrent
                    ? Colors.blue
                    : isAnswered
                    ? Colors.green
                    : Colors.grey,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: isCurrent ? Colors.white :
                  isAnswered ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey),
          ),
        ),
        SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  List<Widget> _buildOptions(TestProvider testProvider, Question question, String currentAnswer) {
    final options = [
      {'key': 'a', 'text': question.optionA},
      {'key': 'b', 'text': question.optionB},
      {'key': 'c', 'text': question.optionC},
      {'key': 'd', 'text': question.optionD},
    ];

    return options.map((option) {
      final isSelected = currentAnswer == option['key'];

      return Card(
        margin: EdgeInsets.symmetric(vertical: 8),
        color: isSelected ? Colors.blue.withOpacity(0.1) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        elevation: 2,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
            radius: 18,
            child: Text(
              option['key']!.toUpperCase(),
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          title: Text(
            option['text']!,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? Colors.blue[900] : Colors.black87,
            ),
          ),
          onTap: () => testProvider.selectAnswer(question.id, option['key']!),
        ),
      );
    }).toList();
  }

  void _submitTest(TestProvider testProvider) {
    _timer.cancel(); // Stop the timer
    final score = testProvider.calculateScore();

    // Calculate initial time based on number of questions
    final initialTime = testProvider.questions.length == 10
        ? 20 * 60
        : testProvider.questions.length * 2 * 60;

    // Calculate time spent in minutes
    // Calculate time spent in minutes
    // Calculate time spent in seconds
    final timeSpentInSeconds = initialTime - _overallTimeRemaining;

    // Delay navigation until after the current build phase
    Future.delayed(Duration.zero, () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TestResultScreen(),
          settings: RouteSettings(
            arguments: {
              'questions': testProvider.questions,
              'answers': testProvider.answers,
              'score': score,
              'timeSpentInSeconds': timeSpentInSeconds, // Changed from timeSpent
              'topicId': widget.topicId,
              'difficulty': 'medium',
            },
          ),
        ),
      );
    });
  }
}






// kuch bhi huaa to chalu code ye hai
//   @override
//   State<TestScreen> createState() => _TestScreenState();
// }
//
// class _TestScreenState extends State<TestScreen> with SingleTickerProviderStateMixin {
//   late Timer _timer;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Animation controller initialize
//     _animationController = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: 1500),
//     )..repeat(reverse: true);
//
//     _fadeAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//
//     _initializeTest();
//   }
//
//   @override
//   void dispose() {
//     _timer.cancel();
//     _animationController.dispose();
//     // TestProvider को reset करें
//     final testProvider = Provider.of<TestProvider>(context, listen: false);
//     testProvider.resetTest();
//     super.dispose();
//   }
//
//   void _initializeTest() {
//     final testProvider = Provider.of<TestProvider>(context, listen: false);
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     // Check authentication
//     if (authProvider.user == null) {
//       Navigator.pushReplacementNamed(context, '/login');
//       return;
//     }
//
//     // पहले test को reset करें
//     testProvider.resetTest();
//
//     // Callback set करें for automatic submission
//     testProvider.onTestComplete = () {
//       _submitTest(testProvider);
//     };
//
//     // Fetch questions after a delay to avoid build conflict
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       testProvider.fetchQuestions(widget.topicId);
//     });
//
//     // Start timer
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       final provider = Provider.of<TestProvider>(context, listen: false);
//       if (provider.testStarted && provider.questionTimeRemaining > 0) {
//         provider.updateTimer();
//
//         if (provider.questionTimeRemaining == 0) {
//           provider.nextQuestion();
//         }
//       }
//     });
//   }
//
//   String _formatTime(int seconds) {
//     final minutes = (seconds / 60).floor();
//     final remainingSeconds = seconds % 60;
//     return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<TestProvider>(
//       builder: (context, testProvider, child) {
//         if (testProvider.loading) {
//           return _buildProfessionalLoadingScreen();
//         }
//
//         if (testProvider.questions.isEmpty) {
//           return _buildNoQuestionsScreen();
//         }
//
//         if (!testProvider.testStarted) {
//           return _buildStartScreen(testProvider);
//         }
//
//         return _buildTestScreen(testProvider);
//       },
//     );
//   }
//
//   Widget _buildProfessionalLoadingScreen() {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Animated Logo/Brand
//             FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 width: 120,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   color: Colors.blue,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.blue.withOpacity(0.3),
//                       blurRadius: 10,
//                       spreadRadius: 3,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   Icons.quiz,
//                   size: 60,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//
//             SizedBox(height: 30),
//
//             // Loading Text with Typing Animation Effect
//             Column(
//               children: [
//                 Text(
//                   'Preparing Your Test',
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.blue[800],
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'Loading questions...',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//
//             SizedBox(height: 40),
//
//             // Modern Progress Indicator
//             Container(
//               width: 200,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[200],
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Stack(
//                 children: [
//                   // Animated Progress Bar
//                   AnimatedBuilder(
//                     animation: _animationController,
//                     builder: (context, child) {
//                       return Container(
//                         width: 200 * _animationController.value,
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [Colors.blue, Colors.lightBlue],
//                             begin: Alignment.centerLeft,
//                             end: Alignment.centerRight,
//                           ),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//
//             SizedBox(height: 20),
//
//             // Loading Dots
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(3, (index) {
//                 return Padding(
//                   padding: const EdgeInsets.all(4.0),
//                   child: AnimatedContainer(
//                     duration: Duration(milliseconds: 500),
//                     width: 8,
//                     height: 8,
//                     decoration: BoxDecoration(
//                       color: Colors.blue.withOpacity(
//                         _animationController.value * 0.8 + 0.2,
//                       ),
//                       shape: BoxShape.circle,
//                     ),
//                   ),
//                 );
//               }),
//             ),
//
//             SizedBox(height: 30),
//
//             // Additional Information
//             Container(
//               padding: EdgeInsets.all(16),
//               margin: EdgeInsets.symmetric(horizontal: 40),
//               decoration: BoxDecoration(
//                 color: Colors.blue[50],
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.blue[100]!),
//               ),
//               child: Row(
//                 children: [
//                   Icon(Icons.lightbulb_outline, color: Colors.orange, size: 20),
//                   SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       'Pro Tip: Read each question carefully before answering',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.blue[800],
//                         fontStyle: FontStyle.italic,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildNoQuestionsScreen() {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Test Preparation'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // Illustration
//               Container(
//                 width: 150,
//                 height: 150,
//                 decoration: BoxDecoration(
//                   color: Colors.blue[50],
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.search_off,
//                   size: 60,
//                   color: Colors.blue,
//                 ),
//               ),
//
//               SizedBox(height: 24),
//
//               // Title
//               Text(
//                 'No Questions Available',
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.blue[800],
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//
//               SizedBox(height: 12),
//
//               // Description
//               Text(
//                 'We couldn\'t find any questions for this topic yet. '
//                     'Our content team is working hard to add more questions.',
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey[600],
//                   height: 1.5,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//
//               SizedBox(height: 8),
//
//               // Topic ID for reference
//               Container(
//                 padding: EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[100],
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.grey[300]!),
//                 ),
//                 child: Text(
//                   'Topic ID: ${widget.topicId}',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                     fontFamily: 'monospace',
//                   ),
//                 ),
//               ),
//
//               SizedBox(height: 32),
//
//               // Action Buttons
//               Column(
//                 children: [
//                   ElevatedButton(
//                     onPressed: () => Provider.of<TestProvider>(context, listen: false).fetchQuestions(widget.topicId),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue,
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: Text('Try Again'),
//                   ),
//
//                   SizedBox(height: 12),
//
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     style: TextButton.styleFrom(
//                       padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
//                     ),
//                     child: Text(
//                       'Back to Topics',
//                       style: TextStyle(color: Colors.blue),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStartScreen(TestProvider testProvider) {
//     // Safe access to timeLimitMinutes
//     final timeLimit = testProvider.questions.isNotEmpty
//         ? testProvider.questions[0].timeLimitMinutes
//         : 1; // Default value
//
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Center(
//           child: Card(
//             elevation: 8,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(24.0),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Header Icon
//                   Container(
//                     width: 80,
//                     height: 80,
//                     decoration: BoxDecoration(
//                       color: Colors.blue,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       Icons.quiz,
//                       size: 40,
//                       color: Colors.white,
//                     ),
//                   ),
//
//                   SizedBox(height: 20),
//
//                   Text(
//                     'Ready to Start Your Test?',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.blue[800],
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//
//                   SizedBox(height: 16),
//
//                   Text(
//                     'You have ${testProvider.questions.length} carefully selected questions to complete. '
//                         'Each question has a $timeLimit-minute time limit.',
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.grey[600],
//                       height: 1.5,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//
//                   SizedBox(height: 24),
//
//                   // Tips List
//                   Container(
//                     padding: EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.blue[50],
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildTipItem('Read each question carefully'),
//                         _buildTipItem('Manage your time wisely'),
//                         _buildTipItem('Review your answers before submitting'),
//                         _buildTipItem('You cannot go back to previous questions'),
//                       ],
//                     ),
//                   ),
//
//                   SizedBox(height: 24),
//
//                   // Start Button
//                   ElevatedButton(
//                     onPressed: testProvider.startTest,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue,
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: Text(
//                       'Start Test',
//                       style: TextStyle(fontSize: 18),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTipItem(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(Icons.check_circle, size: 16, color: Colors.green),
//           SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               text,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.blue[800],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTestScreen(TestProvider testProvider) {
//     if (testProvider.currentQuestionIndex >= testProvider.questions.length) {
//       return Scaffold(
//         body: Center(
//           child: Text('Error: Question not found'),
//         ),
//       );
//     }
//
//     final currentQuestion = testProvider.questions[testProvider.currentQuestionIndex];
//     final currentAnswer = testProvider.getCurrentAnswer();
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Question ${testProvider.currentQuestionIndex + 1} of ${testProvider.questions.length}',
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//         ),
//         actions: [
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: testProvider.questionTimeRemaining < 60
//                   ? Colors.red.withOpacity(0.9)
//                   : Colors.blue.withOpacity(0.9),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Row(
//               children: [
//                 Icon(Icons.timer, size: 22, color: Colors.white),
//                 SizedBox(width: 6),
//                 Text(
//                   _formatTime(testProvider.questionTimeRemaining),
//                   style: TextStyle(
//                     fontSize: 18,
//                     color: Colors.white,
//                     fontFamily: 'monospace',
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(width: 12),
//         ],
//       ),
//       body: Column(
//         children: [
//           if (testProvider.answers.isNotEmpty)
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               color: Colors.green.withOpacity(0.1),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.check_circle, color: Colors.green, size: 20),
//                   SizedBox(width: 8),
//                   Text(
//                     '${testProvider.answers.length}/${testProvider.questions.length} Questions Answered',
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.green[800],
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   // SizedBox(width: 16),
//                   // ElevatedButton(
//                   //   onPressed: () => _submitTest(testProvider),
//                   //   style: ElevatedButton.styleFrom(
//                   //     backgroundColor: Colors.green,
//                   //     foregroundColor: Colors.white,
//                   //     padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                   //     shape: RoundedRectangleBorder(
//                   //       borderRadius: BorderRadius.circular(25),
//                   //     ),
//                   //     elevation: 3,
//                   //   ),
//                   //   child: Row(
//                   //     mainAxisSize: MainAxisSize.min,
//                   //     children: [
//                   //       Icon(Icons.send, size: 18),
//                   //       SizedBox(width: 6),
//                   //       Text(
//                   //         'Submit Test',
//                   //         style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
//                   //       ),
//                   //     ],
//                   //   ),
//                   // ),
//                 ],
//               ),
//             ),
//
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 children: [
//                   Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(20.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Q${testProvider.currentQuestionIndex + 1}: ${currentQuestion.questionText}',
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.blue[900],
//                             ),
//                           ),
//                           SizedBox(height: 20),
//                           ..._buildOptions(testProvider, currentQuestion, currentAnswer),
//                         ],
//                       ),
//                     ),
//                   ),
//
//                   SizedBox(height: 20),
//
//                   // FIXED NEXT/FINISH BUTTON
//                   Container(
//                     width: double.infinity,
//                     padding: EdgeInsets.symmetric(horizontal: 16),
//                     child: ElevatedButton(
//                       onPressed: () {
//                         if (testProvider.currentQuestionIndex == testProvider.questions.length - 1) {
//                           // Last question पर Finish Test button काम करेगा
//                           _submitTest(testProvider);
//                         } else {
//                           testProvider.nextQuestion();
//                         }
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         foregroundColor: Colors.white,
//                         padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 4,
//                         shadowColor: Colors.blue.withOpacity(0.4),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             testProvider.currentQuestionIndex == testProvider.questions.length - 1
//                                 ? 'Finish Test'
//                                 : 'Next Question',
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           SizedBox(width: 8),
//                           Icon(
//                             testProvider.currentQuestionIndex == testProvider.questions.length - 1
//                                 ? Icons.check_circle
//                                 : Icons.arrow_forward,
//                             size: 20,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//
//                   SizedBox(height: 24),
//
//                   // Question Progress
//                   Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Question Progress',
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.blue[900],
//                             ),
//                           ),
//                           SizedBox(height: 12),
//                           _buildQuestionGrid(testProvider),
//                           SizedBox(height: 12),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               _buildLegendItem(Colors.green, 'Answered'),
//                               SizedBox(width: 20),
//                               _buildLegendItem(Colors.blue, 'Current'),
//                               SizedBox(width: 20),
//                               _buildLegendItem(Colors.grey, 'Upcoming'),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildQuestionGrid(TestProvider testProvider) {
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 5,
//         crossAxisSpacing: 8,
//         mainAxisSpacing: 8,
//         childAspectRatio: 1.0,
//       ),
//       itemCount: testProvider.questions.length,
//       itemBuilder: (context, index) {
//         final isAnswered = testProvider.answers
//             .any((a) => a.questionId == testProvider.questions[index].id);
//         final isCurrent = index == testProvider.currentQuestionIndex;
//         final isCompleted = testProvider.completedQuestions.contains(index);
//         final canAccess = index <= testProvider.currentQuestionIndex && !isCompleted;
//
//         return GestureDetector(
//           onTap: canAccess ? () {
//             final provider = Provider.of<TestProvider>(context, listen: false);
//             // Safety check before accessing question
//             if (index < provider.questions.length) {
//               provider.currentQuestionIndex = index;
//               provider.questionTimeRemaining =
//                   provider.questions[index].timeLimitMinutes * 60;
//             }
//           } : null,
//           child: Container(
//             decoration: BoxDecoration(
//               color: isCurrent
//                   ? Colors.blue
//                   : isCompleted
//                   ? Colors.grey[300]
//                   : isAnswered
//                   ? Colors.green
//                   : Colors.grey[100],
//               border: Border.all(
//                 color: isCurrent
//                     ? Colors.blue
//                     : isAnswered
//                     ? Colors.green
//                     : Colors.grey,
//                 width: 2,
//               ),
//               borderRadius: BorderRadius.circular(8),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black12,
//                   blurRadius: 4,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Center(
//               child: Text(
//                 '${index + 1}',
//                 style: TextStyle(
//                   color: isCurrent ? Colors.white :
//                   isAnswered ? Colors.white : Colors.black,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildLegendItem(Color color, String text) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 16,
//           height: 16,
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: BorderRadius.circular(4),
//             border: Border.all(color: Colors.grey),
//           ),
//         ),
//         SizedBox(width: 6),
//         Text(
//           text,
//           style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
//         ),
//       ],
//     );
//   }
//
//   List<Widget> _buildOptions(TestProvider testProvider, Question question, String currentAnswer) {
//     final options = [
//       {'key': 'a', 'text': question.optionA},
//       {'key': 'b', 'text': question.optionB},
//       {'key': 'c', 'text': question.optionC},
//       {'key': 'd', 'text': question.optionD},
//     ];
//
//     return options.map((option) {
//       final isSelected = currentAnswer == option['key'];
//
//       return Card(
//         margin: EdgeInsets.symmetric(vertical: 8),
//         color: isSelected ? Colors.blue.withOpacity(0.1) : null,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//           side: BorderSide(
//             color: isSelected ? Colors.blue : Colors.grey[300]!,
//             width: isSelected ? 2 : 1,
//           ),
//         ),
//         elevation: 2,
//         child: ListTile(
//           leading: CircleAvatar(
//             backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
//             radius: 18,
//             child: Text(
//               option['key']!.toUpperCase(),
//               style: TextStyle(
//                 color: isSelected ? Colors.white : Colors.black,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//           title: Text(
//             option['text']!,
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//               color: isSelected ? Colors.blue[900] : Colors.black87,
//             ),
//           ),
//           onTap: () => testProvider.selectAnswer(question.id, option['key']!),
//         ),
//       );
//     }).toList();
//   }
//
//   void _submitTest(TestProvider testProvider) {
//     final score = testProvider.calculateScore();
//
//     // Delay navigation until after the current build phase
//     Future.delayed(Duration.zero, () {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder: (context) => TestResultScreen(),
//           settings: RouteSettings(
//             arguments: {
//               'questions': testProvider.questions,
//               'answers': testProvider.answers,
//               'score': score,
//               'timeSpent': testProvider.answers.length,
//               'topicId': widget.topicId,
//               'difficulty': 'medium',
//             },
//           ),
//         ),
//       );
//     });
//   }
// }