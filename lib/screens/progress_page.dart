import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../models/QuestionDetail.dart';
import '../models/TestAttempt.dart';
import '../provider/progress_provider.dart';
import '../widgets/custom_loading_widget.dart';

class ProgressPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () =>
            Provider.of<ProgressProvider>(context, listen: false).refreshData(),
        child: Consumer<ProgressProvider>(
          builder: (context, provider, child) {
            if (provider.loading) {
              return CustomLoadingWidget(message: 'Fetching Progress...');
            }
            if (provider.errorMessage.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.errorMessage)),
                );
              });
            }

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: isSmallScreen ? 160 : 200,
                  flexibleSpace: FlexibleSpaceBar(
                    background: _buildHeaderSection(context),
                  ),
                  pinned: true,
                  backgroundColor: Colors.blue[900],
                ),
                SliverToBoxAdapter(
                  child: _buildStatsSection(context),
                ),
                SliverToBoxAdapter(
                  child: _buildRecentTestsSection(context),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[900]!, Colors.blue[800]!],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: screenWidth * 0.4,
              height: screenWidth * 0.4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue[700]!.withOpacity(0.2),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              width: screenWidth * 0.5,
              height: screenWidth * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue[900]!.withOpacity(0.2),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: isSmallScreen ? 8 : 16),
                Text(
                  'Your Progress Dashboard',
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontSize: isSmallScreen ? 20 : 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: isSmallScreen ? 4 : 8),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 16),
                  child: Text(
                    'Track your test performance, analyze trends, and unlock your academic potential.',
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontSize: isSmallScreen ? 12 : 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildStatsSection(BuildContext context) {
    final provider = Provider.of<ProgressProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        childAspectRatio: isSmallScreen ? 1.5 : 1.4,
        mainAxisSpacing: isSmallScreen ? 8 : 12,
        crossAxisSpacing: isSmallScreen ? 8 : 12,
        children: [
          _buildStatCard(
            title: 'Total Tests',
            value: provider.totalTests.toString(),
            icon: Icons.assignment_outlined,
            color: Colors.blue[900]!,
          ),
          _buildStatCard(
            title: 'Average Score',
            value: '${provider.avgScore.round()}%',
            icon: Icons.bar_chart_outlined,
            color: provider.getScoreColor(provider.avgScore),
            iconExtra: Icon(
              provider.getScoreIcon(provider.avgScore),
              color: provider.getScoreColor(provider.avgScore),
              size: isSmallScreen ? 16 : 20,
            ),
          ),
          _buildStatCard(
            title: 'Best Score',
            value: '${provider.bestScore.round()}%',
            icon: Icons.emoji_events_outlined,
            color: provider.getScoreColor(provider.bestScore),
            iconExtra: Icon(
              provider.getScoreIcon(provider.bestScore),
              color: provider.getScoreColor(provider.bestScore),
              size: isSmallScreen ? 16 : 20,
            ),
          ),
          _buildStatCard(
            title: 'Time Spent',
            value: provider.formatTime(provider.totalTimeSpent),
            icon: Icons.timer_outlined,
            color: Colors.blue[700]!,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    Widget? iconExtra,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                if (iconExtra != null) Flexible(child: iconExtra),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontFamily: "Poppins",
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontFamily: "Poppins",
                color: Colors.grey[600],
                fontSize: 10,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildRecentTestsSection(BuildContext context) {
    final provider = Provider.of<ProgressProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Padding(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history,
                  color: Colors.blue[900], size: isSmallScreen ? 18 : 22),
              const SizedBox(width: 8),
              Text(
                'Recent Test Attempts',
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: isSmallScreen ? 18 : 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Review your latest tests and detailed performance breakdowns',
            style: TextStyle(
              fontFamily: "Poppins",
              color: Colors.grey,
              fontSize: isSmallScreen ? 10 : 12,
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 16),
          if (provider.attempts.isEmpty)
            _buildEmptyState(context)
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.attempts.take(10).length,
              itemBuilder: (context, index) {
                final attempt = provider.attempts[index];
                return _buildTestAttemptCard(context, attempt);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            width: isSmallScreen ? 48 : 64,
            height: isSmallScreen ? 48 : 64,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.assignment_outlined,
                size: isSmallScreen ? 24 : 32, color: Colors.grey),
          ),
          SizedBox(height: isSmallScreen ? 8 : 16),
          Text(
            'No Test Attempts Yet',
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start taking tests to track your progress and view detailed analytics!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Poppins",
              color: Colors.grey,
              fontSize: isSmallScreen ? 10 : 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }


  /// ✅ Custom date formatter (replaces intl DateFormat)
  String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return "${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}";
  }

  Widget _buildTestAttemptCard(BuildContext context, TestAttempt attempt) {
    final provider = Provider.of<ProgressProvider>(context);
    final scorePercentage = (attempt.score / 100) * 100;
    final isExpanded = provider.isExpanded(attempt.id);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) {
          provider.toggleAttemptExpansion(attempt.id, expanded);
        },
        leading: Container(
          constraints: BoxConstraints(maxWidth: isSmallScreen ? 50 : 60),
          child: Chip(
            label: Text(
              attempt.difficulty,
              style: TextStyle(
                fontFamily: "Poppins",
                fontSize: isSmallScreen ? 8 : 10,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            backgroundColor: provider.getDifficultyColor(attempt.difficulty).withOpacity(0.1),
            labelStyle: TextStyle(
              fontFamily: "Poppins",
              color: provider.getDifficultyColor(attempt.difficulty),
              fontSize: isSmallScreen ? 8 : 10,
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        title: Text(
          attempt.topicName ?? 'Unknown Topic',
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w500,
            fontSize: isSmallScreen ? 14 : 16,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: isSmallScreen ? 6 : 8,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today,
                          size: isSmallScreen ? 8 : 10, color: Colors.grey),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          formatDate(attempt.createdAt),
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: isSmallScreen ? 8 : 9,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer,
                          size: isSmallScreen ? 8 : 10, color: Colors.grey),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          provider.formatTime(attempt.timeTakenSeconds),
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: isSmallScreen ? 8 : 9,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6, vertical: 4),
          decoration: BoxDecoration(
            color: provider.getScoreColor(scorePercentage).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                provider.getScoreIcon(scorePercentage),
                size: isSmallScreen ? 12 : 14,
                color: provider.getScoreColor(scorePercentage),
              ),
              const SizedBox(width: 4),
              Text(
                '${scorePercentage.round()}%',
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: isSmallScreen ? 10 : 11,
                  fontWeight: FontWeight.bold,
                  color: provider.getScoreColor(scorePercentage),
                ),
              ),
            ],
          ),
        ),
        children: [
          if (isExpanded) _buildAttemptDetails(context, attempt),
        ],
      ),
    );
  }

  Widget _buildAttemptDetails(BuildContext context, TestAttempt attempt) {
    final provider = Provider.of<ProgressProvider>(context);
    final details = provider.getQuestionDetails(attempt.id);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    if (details == null) {
      return Padding(
        padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            children: List.generate(
              3,
                  (_) => Container(
                height: isSmallScreen ? 80 : 100,
                margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Breakdown',
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 16),
          _buildPerformanceStats(details, context),
          SizedBox(height: isSmallScreen ? 8 : 16),
          Text(
            'Question Details',
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 16),
          ...details.map((question) => _buildQuestionWidget(question, context)).toList(),
        ],
      ),
    );
  }


  Widget _buildPerformanceStats(List<QuestionDetail> details, BuildContext context) {
    final total = details.length;
    final attempted = details.where((q) => q.userAnswer != null && q.userAnswer!.isNotEmpty).length;
    final correct = details.where((q) => q.isCorrect).length;
    final incorrect = attempted - correct;
    final notAttempted = total - attempted;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      childAspectRatio: isSmallScreen ? 2.0 : 1.8,
      mainAxisSpacing: isSmallScreen ? 8 : 12,
      crossAxisSpacing: isSmallScreen ? 8 : 12,
      children: [
        _buildStatItem('Total Questions', '$total', Colors.blue[900]!,context),
        _buildStatItem('Attempted', '$attempted/$total', Colors.orange,context),
        _buildStatItem('Correct', '$correct/$attempted', Colors.green,context),
        _buildStatItem('Incorrect', '$incorrect/$attempted', Colors.red,context),
        _buildStatItem('Not Attempted', '$notAttempted/$total', Colors.grey,context),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, Color color, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: isSmallScreen ? 4 : 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: isSmallScreen ? 8 : 10,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionWidget(QuestionDetail question, BuildContext context) {
    final isAttempted = question.userAnswer != null && question.userAnswer!.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Container(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: isAttempted
            ? (question.isCorrect ? Colors.green.withOpacity(0.05) : Colors.red.withOpacity(0.05))
            : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAttempted
              ? (question.isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2))
              : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    question.question,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w500,
                      fontSize: isSmallScreen ? 12 : 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 6 : 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isAttempted
                        ? (question.isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2))
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isAttempted
                        ? (question.isCorrect ? 'Correct' : 'Incorrect')
                        : 'Not Attempted',
                    style: TextStyle(
                      fontFamily: "Poppins",
                      color: isAttempted
                          ? (question.isCorrect ? Colors.green : Colors.red)
                          : Colors.grey,
                      fontSize: isSmallScreen ? 8 : 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 8 : 16),
            Text(
              'Options:',
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w500,
                fontSize: isSmallScreen ? 10 : 12,
              ),
            ),
            SizedBox(height: isSmallScreen ? 4 : 8),
            Column(
              children: question.options.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                final optionLetter = String.fromCharCode(65 + index);

                final isUserAnswer = isAttempted && question.userAnswer == option;
                final isCorrectAnswer = question.correctAnswer == option;

                return Container(
                  margin: EdgeInsets.only(bottom: 4),
                  child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: isSmallScreen ? 20 : 24,
                      height: isSmallScreen ? 20 : 24,
                      decoration: BoxDecoration(
                        color: isUserAnswer
                            ? (question.isCorrect ? Colors.green : Colors.red)
                            : (isCorrectAnswer ? Colors.green : Colors.transparent),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isUserAnswer || isCorrectAnswer
                              ? Colors.transparent
                              : Colors.grey.withOpacity(0.3),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          optionLetter,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: isSmallScreen ? 8 : 10,
                            color: isUserAnswer || isCorrectAnswer ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      option,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: isSmallScreen ? 10 : 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: isSmallScreen ? 8 : 16),
            if (isAttempted) ...[
              Text(
                'Your Answer: ${question.userAnswer}',
                style: TextStyle(
                  fontFamily: "Poppins",
                  color: question.isCorrect ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                  fontSize: isSmallScreen ? 10 : 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: isSmallScreen ? 4 : 6),
            ],
            Text(
              'Correct Answer: ${question.correctAnswer}',
              style: TextStyle(
                fontFamily: "Poppins",
                color: Colors.green,
                fontWeight: FontWeight.w500,
                fontSize: isSmallScreen ? 10 : 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            if (question.explanation != null && question.explanation!.isNotEmpty) ...[
              SizedBox(height: isSmallScreen ? 8 : 12),
              Text(
                'Explanation:',
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                  fontSize: isSmallScreen ? 10 : 12,
                ),
              ),
              SizedBox(height: isSmallScreen ? 4 : 6),
              Text(
                question.explanation!,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: isSmallScreen ? 10 : 12,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              ),
            ],
          ],
        ),
      ),
    );
  }

}















// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:provider/provider.dart';
// import 'package:shimmer/shimmer.dart';
// import '../models/QuestionDetail.dart';
// import '../models/TestAttempt.dart';
// import '../provider/progress_provider.dart';
// import '../widgets/custom_loading_widget.dart';
//
// class ProgressPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Scaffold(
//       body: RefreshIndicator(
//         onRefresh: () => Provider.of<ProgressProvider>(context, listen: false).refreshData(),
//         child: Consumer<ProgressProvider>(
//           builder: (context, provider, child) {
//             if (provider.loading) {
//               return CustomLoadingWidget(message: 'Fetching Progress...');
//             }
//             if (provider.errorMessage.isNotEmpty) {
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(provider.errorMessage)),
//                 );
//               });
//             }
//
//             return CustomScrollView(
//               slivers: [
//                 SliverAppBar(
//                   expandedHeight: isSmallScreen ? 160 : 200,
//                   flexibleSpace: FlexibleSpaceBar(
//                     background: _buildHeaderSection(context),
//                   ),
//                   pinned: true,
//                   backgroundColor: Colors.blue[900],
//                 ),
//                 SliverToBoxAdapter(
//                   child: _buildStatsSection(context),
//                 ),
//                 SliverToBoxAdapter(
//                   child: _buildRecentTestsSection(context),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeaderSection(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.blue[900]!, Colors.blue[800]!],
//         ),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: -50,
//             left: -50,
//             child: Container(
//               width: screenWidth * 0.4,
//               height: screenWidth * 0.4,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.blue[700]!.withOpacity(0.2),
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: -80,
//             right: -80,
//             child: Container(
//               width: screenWidth * 0.5,
//               height: screenWidth * 0.5,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.blue[900]!.withOpacity(0.2),
//               ),
//             ),
//           ),
//           Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(height: isSmallScreen ? 8 : 16),
//                 Text(
//                   'Your Progress Dashboard',
//                   style: GoogleFonts.poppins(
//                     fontSize: isSmallScreen ? 20 : 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: isSmallScreen ? 4 : 8),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 16),
//                   child: Text(
//                     'Track your test performance, analyze trends, and unlock your academic potential.',
//                     style: GoogleFonts.poppins(
//                       fontSize: isSmallScreen ? 12 : 14,
//                       color: Colors.white70,
//                     ),
//                     textAlign: TextAlign.center,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatsSection(BuildContext context) {
//     final provider = Provider.of<ProgressProvider>(context);
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Container(
//       padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
//       child: GridView.count(
//         crossAxisCount: 2,
//         shrinkWrap: true,
//         physics: NeverScrollableScrollPhysics(),
//         childAspectRatio: isSmallScreen ? 1.5 : 1.4, // Adjusted for more height
//         mainAxisSpacing: isSmallScreen ? 8 : 12,
//         crossAxisSpacing: isSmallScreen ? 8 : 12,
//         children: [
//           _buildStatCard(
//             title: 'Total Tests',
//             value: provider.totalTests.toString(),
//             icon: Icons.assignment_outlined,
//             color: Colors.blue[900]!,
//           ),
//           _buildStatCard(
//             title: 'Average Score',
//             value: '${provider.avgScore.round()}%',
//             icon: Icons.bar_chart_outlined,
//             color: provider.getScoreColor(provider.avgScore),
//             iconExtra: Icon(
//               provider.getScoreIcon(provider.avgScore),
//               color: provider.getScoreColor(provider.avgScore),
//               size: isSmallScreen ? 16 : 20,
//             ),
//           ),
//           _buildStatCard(
//             title: 'Best Score',
//             value: '${provider.bestScore.round()}%',
//             icon: Icons.emoji_events_outlined,
//             color: provider.getScoreColor(provider.bestScore),
//             iconExtra: Icon(
//               provider.getScoreIcon(provider.bestScore),
//               color: provider.getScoreColor(provider.bestScore),
//               size: isSmallScreen ? 16 : 20,
//             ),
//           ),
//           _buildStatCard(
//             title: 'Time Spent',
//             value: provider.formatTime(provider.totalTimeSpent),
//             icon: Icons.timer_outlined,
//             color: Colors.blue[700]!,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatCard({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     Widget? iconExtra,
//   }) {
//     return AnimatedContainer(
//       duration: Duration(milliseconds: 300),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 10,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(12),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Flexible(
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: color.withOpacity(0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(icon, color: color, size: 20),
//                   ),
//                   if (iconExtra != null) Flexible(child: iconExtra),
//                 ],
//               ),
//             ),
//             SizedBox(height: 8),
//             Flexible(
//               child: Text(
//                 value,
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: color,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             SizedBox(height: 4),
//             Flexible(
//               child: Text(
//                 title,
//                 style: GoogleFonts.poppins(
//                   color: Colors.grey[600],
//                   fontSize: 10,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildRecentTestsSection(BuildContext context) {
//     final provider = Provider.of<ProgressProvider>(context);
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Padding(
//       padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.history, color: Colors.blue[900], size: isSmallScreen ? 18 : 22),
//               SizedBox(width: 8),
//               Text(
//                 'Recent Test Attempts',
//                 style: GoogleFonts.poppins(
//                   fontSize: isSmallScreen ? 18 : 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.blue[900],
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Review your latest tests and detailed performance breakdowns',
//             style: GoogleFonts.poppins(
//               color: Colors.grey,
//               fontSize: isSmallScreen ? 10 : 12,
//             ),
//           ),
//           SizedBox(height: isSmallScreen ? 8 : 16),
//           if (provider.attempts.isEmpty)
//             _buildEmptyState(context)
//           else
//             ListView.builder(
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               itemCount: provider.attempts.take(10).length,
//               itemBuilder: (context, index) {
//                 final attempt = provider.attempts[index];
//                 return _buildTestAttemptCard(context, attempt);
//               },
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmptyState(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Container(
//       padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         children: [
//           Container(
//             width: isSmallScreen ? 48 : 64,
//             height: isSmallScreen ? 48 : 64,
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               shape: BoxShape.circle,
//             ),
//             child: Icon(Icons.assignment_outlined, size: isSmallScreen ? 24 : 32, color: Colors.grey),
//           ),
//           SizedBox(height: isSmallScreen ? 8 : 16),
//           Text(
//             'No Test Attempts Yet',
//             style: GoogleFonts.poppins(
//               fontSize: isSmallScreen ? 14 : 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Start taking tests to track your progress and view detailed analytics!',
//             textAlign: TextAlign.center,
//             style: GoogleFonts.poppins(
//               color: Colors.grey,
//               fontSize: isSmallScreen ? 10 : 12,
//             ),
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTestAttemptCard(BuildContext context, TestAttempt attempt) {
//     final provider = Provider.of<ProgressProvider>(context);
//     final scorePercentage = (attempt.score / 100) * 100;
//     final isExpanded = provider.isExpanded(attempt.id);
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Container(
//       margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 6,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: ExpansionTile(
//         initiallyExpanded: isExpanded,
//         onExpansionChanged: (expanded) {
//           provider.toggleAttemptExpansion(attempt.id, expanded);
//         },
//         leading: Container(
//           constraints: BoxConstraints(maxWidth: isSmallScreen ? 50 : 60),
//           child: Chip(
//             label: Text(
//               attempt.difficulty,
//               style: GoogleFonts.poppins(fontSize: isSmallScreen ? 8 : 10),
//               overflow: TextOverflow.ellipsis,
//             ),
//             backgroundColor: provider.getDifficultyColor(attempt.difficulty).withOpacity(0.1),
//             labelStyle: GoogleFonts.poppins(
//               color: provider.getDifficultyColor(attempt.difficulty),
//               fontSize: isSmallScreen ? 8 : 10,
//             ),
//             materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           ),
//         ),
//         title: Text(
//           attempt.topicName ?? 'Unknown Topic',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w500,
//             fontSize: isSmallScreen ? 14 : 16,
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         subtitle: Padding(
//           padding: EdgeInsets.only(top: 4),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Wrap(
//                 spacing: isSmallScreen ? 6 : 8,
//                 runSpacing: 4,
//                 children: [
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.calendar_today, size: isSmallScreen ? 8 : 10, color: Colors.grey),
//                       SizedBox(width: 4),
//                       Flexible(
//                         child: Text(
//                           DateFormat('MMM dd, yyyy').format(attempt.createdAt),
//                           style: GoogleFonts.poppins(
//                             fontSize: isSmallScreen ? 8 : 9,
//                             color: Colors.grey,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.timer, size: isSmallScreen ? 8 : 10, color: Colors.grey),
//                       SizedBox(width: 4),
//                       Flexible(
//                         child: Text(
//                           provider.formatTime(attempt.timeTakenSeconds),
//                           style: GoogleFonts.poppins(
//                             fontSize: isSmallScreen ? 8 : 9,
//                             color: Colors.grey,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         trailing: Container(
//           padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6, vertical: 4),
//           decoration: BoxDecoration(
//             color: provider.getScoreColor(scorePercentage).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 provider.getScoreIcon(scorePercentage),
//                 size: isSmallScreen ? 12 : 14,
//                 color: provider.getScoreColor(scorePercentage),
//               ),
//               SizedBox(width: 4),
//               Text(
//                 '${scorePercentage.round()}%',
//                 style: GoogleFonts.poppins(
//                   fontSize: isSmallScreen ? 10 : 11,
//                   fontWeight: FontWeight.bold,
//                   color: provider.getScoreColor(scorePercentage),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         children: [
//           if (isExpanded) _buildAttemptDetails(context, attempt),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAttemptDetails(BuildContext context, TestAttempt attempt) {
//     final provider = Provider.of<ProgressProvider>(context);
//     final details = provider.getQuestionDetails(attempt.id);
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     if (details == null) {
//       return Padding(
//         padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
//         child: Shimmer.fromColors(
//           baseColor: Colors.grey[300]!,
//           highlightColor: Colors.grey[100]!,
//           child: Column(
//             children: List.generate(
//               3,
//                   (_) => Container(
//                 height: isSmallScreen ? 80 : 100,
//                 margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 16),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Padding(
//       padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Performance Breakdown',
//             style: GoogleFonts.poppins(
//               fontSize: isSmallScreen ? 16 : 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue[900],
//             ),
//           ),
//           SizedBox(height: isSmallScreen ? 8 : 16),
//           _buildPerformanceStats(details,context),
//           SizedBox(height: isSmallScreen ? 8 : 16),
//           Text(
//             'Question Details',
//             style: GoogleFonts.poppins(
//               fontSize: isSmallScreen ? 16 : 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.blue[900],
//             ),
//           ),
//           SizedBox(height: isSmallScreen ? 8 : 16),
//           ...details.map((question) => _buildQuestionWidget(question,context)).toList(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPerformanceStats(List<QuestionDetail> details, BuildContext context) {
//     final total = details.length;
//     final attempted = details.where((q) => q.userAnswer != null && q.userAnswer!.isNotEmpty).length;
//     final correct = details.where((q) => q.isCorrect).length;
//     final incorrect = attempted - correct;
//     final notAttempted = total - attempted;
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return GridView.count(
//       crossAxisCount: 2,
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       childAspectRatio: isSmallScreen ? 2.0 : 1.8,
//       mainAxisSpacing: isSmallScreen ? 8 : 12,
//       crossAxisSpacing: isSmallScreen ? 8 : 12,
//       children: [
//         _buildStatItem('Total Questions', '$total', Colors.blue[900]!,context),
//         _buildStatItem('Attempted', '$attempted/$total', Colors.orange,context),
//         _buildStatItem('Correct', '$correct/$attempted', Colors.green,context),
//         _buildStatItem('Incorrect', '$incorrect/$attempted', Colors.red,context),
//         _buildStatItem('Not Attempted', '$notAttempted/$total', Colors.grey,context),
//       ],
//     );
//   }
//
//   Widget _buildStatItem(String label, String value, Color color,BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Flexible(
//               child: Text(
//                 value,
//                 style: GoogleFonts.poppins(
//                   fontSize: isSmallScreen ? 14 : 16,
//                   fontWeight: FontWeight.bold,
//                   color: color,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             SizedBox(height: isSmallScreen ? 4 : 6),
//             Flexible(
//               child: Text(
//                 label,
//                 style: GoogleFonts.poppins(
//                   fontSize: isSmallScreen ? 8 : 10,
//                   color: Colors.grey[600],
//                 ),
//                 textAlign: TextAlign.center,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuestionWidget(QuestionDetail question, BuildContext context) {
//     final isAttempted = question.userAnswer != null && question.userAnswer!.isNotEmpty;
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 360;
//
//     return Container(
//       margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
//       decoration: BoxDecoration(
//         color: isAttempted
//             ? (question.isCorrect ? Colors.green.withOpacity(0.05) : Colors.red.withOpacity(0.05))
//             : Colors.grey.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: isAttempted
//               ? (question.isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2))
//               : Colors.grey.withOpacity(0.2),
//         ),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(isSmallScreen ? 8 : 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Flexible(
//                   child: Text(
//                     question.question,
//                     style: GoogleFonts.poppins(
//                       fontWeight: FontWeight.w500,
//                       fontSize: isSmallScreen ? 12 : 14,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 2,
//                   ),
//                 ),
//                 SizedBox(width: 8),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 6 : 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: isAttempted
//                         ? (question.isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2))
//                         : Colors.grey.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     isAttempted
//                         ? (question.isCorrect ? 'Correct' : 'Incorrect')
//                         : 'Not Attempted',
//                     style: GoogleFonts.poppins(
//                       color: isAttempted
//                           ? (question.isCorrect ? Colors.green : Colors.red)
//                           : Colors.grey,
//                       fontSize: isSmallScreen ? 8 : 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: isSmallScreen ? 8 : 16),
//             Text(
//               'Options:',
//               style: GoogleFonts.poppins(
//                 fontWeight: FontWeight.w500,
//                 fontSize: isSmallScreen ? 10 : 12,
//               ),
//             ),
//             SizedBox(height: isSmallScreen ? 4 : 8),
//             Column(
//               children: question.options.asMap().entries.map((entry) {
//                 final index = entry.key;
//                 final option = entry.value;
//                 final optionLetter = String.fromCharCode(65 + index);
//
//                 final isUserAnswer = isAttempted && question.userAnswer == option;
//                 final isCorrectAnswer = question.correctAnswer == option;
//
//                 return Container(
//                   margin: EdgeInsets.only(bottom: 4),
//                   child: ListTile(
//                     dense: true,
//                     contentPadding: EdgeInsets.zero,
//                     leading: Container(
//                       width: isSmallScreen ? 20 : 24,
//                       height: isSmallScreen ? 20 : 24,
//                       decoration: BoxDecoration(
//                         color: isUserAnswer
//                             ? (question.isCorrect ? Colors.green : Colors.red)
//                             : (isCorrectAnswer ? Colors.green : Colors.transparent),
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: isUserAnswer || isCorrectAnswer
//                               ? Colors.transparent
//                               : Colors.grey.withOpacity(0.3),
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           optionLetter,
//                           style: GoogleFonts.poppins(
//                             fontSize: isSmallScreen ? 8 : 10,
//                             color: isUserAnswer || isCorrectAnswer ? Colors.white : Colors.black,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                     title: Text(
//                       option,
//                       style: GoogleFonts.poppins(fontSize: isSmallScreen ? 10 : 12),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//             SizedBox(height: isSmallScreen ? 8 : 16),
//             if (isAttempted) ...[
//               Text(
//                 'Your Answer: ${question.userAnswer}',
//                 style: GoogleFonts.poppins(
//                   color: question.isCorrect ? Colors.green : Colors.red,
//                   fontWeight: FontWeight.w500,
//                   fontSize: isSmallScreen ? 10 : 12,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//               SizedBox(height: isSmallScreen ? 4 : 6),
//             ],
//             Text(
//               'Correct Answer: ${question.correctAnswer}',
//               style: GoogleFonts.poppins(
//                 color: Colors.green,
//                 fontWeight: FontWeight.w500,
//                 fontSize: isSmallScreen ? 10 : 12,
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//             if (question.explanation != null && question.explanation!.isNotEmpty) ...[
//               SizedBox(height: isSmallScreen ? 8 : 12),
//               Text(
//                 'Explanation:',
//                 style: GoogleFonts.poppins(
//                   fontWeight: FontWeight.w500,
//                   fontSize: isSmallScreen ? 10 : 12,
//                 ),
//               ),
//               SizedBox(height: isSmallScreen ? 4 : 6),
//               Text(
//                 question.explanation!,
//                 style: GoogleFonts.poppins(fontSize: isSmallScreen ? 10 : 12),
//                 overflow: TextOverflow.ellipsis,
//                 maxLines: 3,
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }





// this is final working code
//import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import '../models/QuestionDetail.dart';
// import '../models/TestAttempt.dart';
// import '../provider/progress_provider.dart';
// import '../widgets/custom_loading_widget.dart';
//
// class ProgressPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Consumer<ProgressProvider>(
//         builder: (context, provider, child) {
//           if (provider.loading) {
//             return CustomLoadingWidget();
//           }
//
//           return CustomScrollView(
//             slivers: [
//               // Header Section
//               SliverAppBar(
//                 expandedHeight: 200,
//                 flexibleSpace: FlexibleSpaceBar(
//                   background: _buildHeaderSection(),
//                 ),
//                 pinned: true,
//               ),
//
//               // Stats Cards
//               SliverToBoxAdapter(
//                 child: _buildStatsSection(context),
//               ),
//
//               // Recent Tests
//               SliverToBoxAdapter(
//                 child: _buildRecentTestsSection(context),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildHeaderSection() {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.blue[800]!, Colors.indigo[900]!],
//         ),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: -50,
//             left: -50,
//             child: Container(
//               width: 150,
//               height: 150,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.amber.withOpacity(0.2),
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: -80,
//             right: -80,
//             child: Container(
//               width: 200,
//               height: 200,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.blue.withOpacity(0.2),
//               ),
//             ),
//           ),
//           Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(height: 16),
//                 Text(
//                   'Your Progress Dashboard',
//                   style: TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 8),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 16),
//                   child: Text(
//                     'Track your test performance, analyze trends, and unlock your academic potential with detailed insights.',
//                     style: TextStyle(
//                       color: Colors.white70,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatsSection(BuildContext context) {
//     final provider = Provider.of<ProgressProvider>(context);
//
//     return Container(
//       padding: EdgeInsets.all(16),
//       child: GridView.count(
//         crossAxisCount: 2,
//         shrinkWrap: true,
//         physics: NeverScrollableScrollPhysics(),
//         childAspectRatio: 1.2,
//         mainAxisSpacing: 16,
//         crossAxisSpacing: 16,
//         children: [
//           _buildStatCard(
//             title: 'Total Tests',
//             value: provider.totalTests.toString(),
//             icon: Icons.assignment_outlined,
//             color: Colors.blue,
//           ),
//           _buildStatCard(
//             title: 'Average Score',
//             value: '${provider.avgScore.round()}%',
//             icon: Icons.bar_chart_outlined,
//             color: provider.getScoreColor(provider.avgScore),
//             iconExtra: Icon(provider.getScoreIcon(provider.avgScore),
//                 color: provider.getScoreColor(provider.avgScore), size: 20),
//           ),
//           _buildStatCard(
//             title: 'Best Score',
//             value: '${provider.bestScore.round()}%',
//             icon: Icons.emoji_events_outlined,
//             color: provider.getScoreColor(provider.bestScore),
//             iconExtra: Icon(provider.getScoreIcon(provider.bestScore),
//                 color: provider.getScoreColor(provider.bestScore), size: 20),
//           ),
//           _buildStatCard(
//             title: 'Time Spent',
//             value: provider.formatTime(provider.totalTimeSpent),
//             icon: Icons.timer_outlined,
//             color: Colors.purple,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatCard({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     Widget? iconExtra,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 10,
//             offset: Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Container(
//                   padding: EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(icon, color: color, size: 22),
//                 ),
//                 if (iconExtra != null) iconExtra,
//               ],
//             ),
//             SizedBox(height: 16),
//             Text(
//               value,
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               title,
//               style: TextStyle(
//                 color: Colors.grey[600],
//                 fontSize: 12,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildRecentTestsSection(BuildContext context) {
//     final provider = Provider.of<ProgressProvider>(context);
//
//     return Padding(
//       padding: EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.history, color: Colors.blue, size: 22),
//               SizedBox(width: 8),
//               Text(
//                 'Recent Test Attempts',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Review your latest tests and detailed performance breakdowns',
//             style: TextStyle(color: Colors.grey, fontSize: 12),
//           ),
//           SizedBox(height: 16),
//           if (provider.attempts.isEmpty)
//             _buildEmptyState()
//           else
//             Column(
//               children: provider.attempts.take(10).map((attempt) {
//                 return _buildTestAttemptCard(context, attempt);
//               }).toList(),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Container(
//       padding: EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         children: [
//           Container(
//             width: 64,
//             height: 64,
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               shape: BoxShape.circle,
//             ),
//             child: Icon(Icons.assignment_outlined, size: 32, color: Colors.grey),
//           ),
//           SizedBox(height: 16),
//           Text(
//             'No Test Attempts Yet',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 8),
//           Text(
//             'Start taking tests to track your progress and view detailed analytics!',
//             textAlign: TextAlign.center,
//             style: TextStyle(color: Colors.grey, fontSize: 12),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTestAttemptCard(BuildContext context, TestAttempt attempt) {
//     final provider = Provider.of<ProgressProvider>(context);
//     final scorePercentage = (attempt.score / 100) * 100;
//     final isExpanded = provider.isExpanded(attempt.id);
//
//     return Container(
//       margin: EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 6,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: ExpansionTile(
//         initiallyExpanded: isExpanded,
//         onExpansionChanged: (expanded) {
//           if (expanded) {
//             provider.toggleAttemptExpansion(attempt.id);
//           }
//         },
//         leading: Container(
//           constraints: BoxConstraints(maxWidth: 80),
//           child: Chip(
//             label: Text(
//               attempt.difficulty,
//               style: TextStyle(fontSize: 10),
//               overflow: TextOverflow.ellipsis,
//             ),
//             backgroundColor: provider.getDifficultyColor(attempt.difficulty).withOpacity(0.1),
//             labelStyle: TextStyle(
//               color: provider.getDifficultyColor(attempt.difficulty),
//               fontSize: 10,
//             ),
//             materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           ),
//         ),
//         title: Text(
//           attempt.topicName ?? 'Unknown Topic',
//           style: TextStyle(fontWeight: FontWeight.w500),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         subtitle: Padding(
//           padding: EdgeInsets.only(top: 4),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.calendar_today, size: 12, color: Colors.grey),
//                   SizedBox(width: 4),
//                   Text(
//                     DateFormat('MMM dd, yyyy').format(attempt.createdAt),
//                     style: TextStyle(fontSize: 10, color: Colors.grey),
//                   ),
//                   SizedBox(width: 12),
//                   Icon(Icons.timer, size: 12, color: Colors.grey),
//                   SizedBox(width: 4),
//                   Text(
//                     provider.formatTime(attempt.timeTakenSeconds),
//                     style: TextStyle(fontSize: 10, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         trailing: Container(
//           padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//           decoration: BoxDecoration(
//             color: provider.getScoreColor(scorePercentage).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(provider.getScoreIcon(scorePercentage),
//                   size: 16, color: provider.getScoreColor(scorePercentage)),
//               SizedBox(width: 4),
//               Text(
//                 '${scorePercentage.round()}%',
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.bold,
//                   color: provider.getScoreColor(scorePercentage),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         children: [
//           if (isExpanded)
//             _buildAttemptDetails(context, attempt)
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAttemptDetails(BuildContext context, TestAttempt attempt) {
//     final provider = Provider.of<ProgressProvider>(context);
//     final details = provider.getQuestionDetails(attempt.id);
//
//     if (details == null) {
//       return Padding(
//         padding: EdgeInsets.all(16),
//         child: Center(child: CircularProgressIndicator()),
//       );
//     }
//
//     return Padding(
//       padding: EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Performance Breakdown',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 16),
//           _buildPerformanceStats(details),
//           SizedBox(height: 16),
//           Text(
//             'Question Details',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 16),
//           ...details.map((question) => _buildQuestionWidget(question)).toList(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPerformanceStats(List<QuestionDetail> details) {
//     final total = details.length;
//     final attempted = details.where((q) => q.userAnswer != null && q.userAnswer!.isNotEmpty).length;
//     final correct = details.where((q) => q.isCorrect).length;
//     final incorrect = attempted - correct;
//     final notAttempted = total - attempted;
//
//     return GridView.count(
//       crossAxisCount: 2,
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       childAspectRatio: 1.8,
//       mainAxisSpacing: 12,
//       crossAxisSpacing: 12,
//       children: [
//         _buildStatItem('Total Questions', '$total', Colors.blue),
//         _buildStatItem('Attempted', '$attempted/$total', Colors.orange),
//         _buildStatItem('Correct', '$correct/$attempted', Colors.green),
//         _buildStatItem('Incorrect', '$incorrect/$attempted', Colors.red),
//         _buildStatItem('Not Attempted', '$notAttempted/$total', Colors.grey),
//       ],
//     );
//   }
//
//   Widget _buildStatItem(String label, String value, Color color) {
//     return Container(
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(12),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               value,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//             SizedBox(height: 6),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 10,
//                 color: Colors.grey[600],
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuestionWidget(QuestionDetail question) {
//     final isAttempted = question.userAnswer != null && question.userAnswer!.isNotEmpty;
//
//     return Container(
//       margin: EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: isAttempted
//             ? (question.isCorrect ? Colors.green.withOpacity(0.05) : Colors.red.withOpacity(0.05))
//             : Colors.grey.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: isAttempted
//               ? (question.isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2))
//               : Colors.grey.withOpacity(0.2),
//         ),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Text(
//                     question.question,
//                     style: TextStyle(fontWeight: FontWeight.w500),
//                   ),
//                 ),
//                 SizedBox(width: 8),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: isAttempted
//                         ? (question.isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2))
//                         : Colors.grey.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     isAttempted
//                         ? (question.isCorrect ? 'Correct' : 'Incorrect')
//                         : 'Not Attempted',
//                     style: TextStyle(
//                       color: isAttempted
//                           ? (question.isCorrect ? Colors.green : Colors.red)
//                           : Colors.grey,
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 16),
//             Text('Options:', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
//             SizedBox(height: 8),
//             Column(
//               children: question.options.asMap().entries.map((entry) {
//                 final index = entry.key;
//                 final option = entry.value;
//                 final optionLetter = String.fromCharCode(65 + index);
//
//                 // Check if this option is user's answer or correct answer
//                 final isUserAnswer = isAttempted && question.userAnswer == option;
//                 final isCorrectAnswer = question.correctAnswer == option;
//
//                 return Container(
//                   margin: EdgeInsets.only(bottom: 4),
//                   child: ListTile(
//                     dense: true,
//                     contentPadding: EdgeInsets.zero,
//                     leading: Container(
//                       width: 24,
//                       height: 24,
//                       decoration: BoxDecoration(
//                         color: isUserAnswer
//                             ? (question.isCorrect ? Colors.green : Colors.red)
//                             : (isCorrectAnswer ? Colors.green : Colors.transparent),
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: isUserAnswer || isCorrectAnswer
//                               ? Colors.transparent
//                               : Colors.grey.withOpacity(0.3),
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(optionLetter,
//                             style: TextStyle(
//                                 fontSize: 10,
//                                 color: isUserAnswer || isCorrectAnswer ? Colors.white : Colors.black,
//                                 fontWeight: FontWeight.bold)),
//                       ),
//                     ),
//                     title: Text(option, style: TextStyle(fontSize: 12)),
//                   ),
//                 );
//               }).toList(),
//             ),
//             SizedBox(height: 16),
//             if (isAttempted) ...[
//               Text('Your Answer: ${question.userAnswer}',
//                   style: TextStyle(
//                       color: question.isCorrect ? Colors.green : Colors.red,
//                       fontWeight: FontWeight.w500,
//                       fontSize: 12)),
//               SizedBox(height: 6),
//             ],
//             Text('Correct Answer: ${question.correctAnswer}',
//                 style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500, fontSize: 12)),
//             if (question.explanation != null && question.explanation!.isNotEmpty) ...[
//               SizedBox(height: 12),
//               Text('Explanation:', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
//               SizedBox(height: 6),
//               Text(question.explanation!, style: TextStyle(fontSize: 12)),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }