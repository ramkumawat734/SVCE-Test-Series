import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_app/screens/category_screen.dart';
import '../models/test_series_model.dart';
import '../provider/test_series_provider.dart';
import '../widgets/custom_loading_widget.dart';

class TestSeriesScreen extends StatefulWidget {
  const TestSeriesScreen({super.key});

  @override
  State<TestSeriesScreen> createState() => _TestSeriesScreenState();
}

class _TestSeriesScreenState extends State<TestSeriesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _loadData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _loadData() {
    final provider = Provider.of<TestSeriesProvider>(context, listen: false);
    provider.fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      body: Consumer<TestSeriesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const CustomLoadingWidget(message: 'Loading Test Series...');
          }

          if (provider.errorMessage != null) {
            return _buildErrorScreen(provider.errorMessage!, provider);
          }

          if (provider.categories.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async => _loadData(),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 180,
                  floating: false,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade700, Colors.purple.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school,
                              size: 50,
                              color: Colors.white,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Test Series',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Prepare for your campus placements',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Text(
                      '${provider.categories.length} Categories Available',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final category = provider.categories[index];
                        return _buildDynamicCategoryCard(category, context);
                      },
                      childCount: provider.categories.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 30),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDynamicCategoryCard(Category category, BuildContext context) {
    final color = _getColorFromText(category.name);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryScreen(categoryId: category.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              top: -15,
              child: Icon(
                Icons.menu_book,
                size: 70,
                color: color.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getDynamicIcon(category.name),
                          size: 28,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        category.name,
                        style: TextStyle(
                          fontSize: _getTitleFontSize(category.name),
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        category.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatChip(
                        '${category.topics}',
                        'Topics',
                        color.withOpacity(0.1),
                        color,
                      ),
                      _buildStatChip(
                        '${category.questions}',
                        'Qs',
                        color.withOpacity(0.1),
                        color,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String value, String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$value $label',
        style: TextStyle(
          fontSize: 10,
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getColorFromText(String text) {
    final colors = [
      Colors.blue.shade600,
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.purple.shade600,
      Colors.red.shade600,
      Colors.teal.shade600,
      Colors.indigo.shade600,
      Colors.pink.shade600,
    ];
    final hash = text.hashCode;
    return colors[hash % colors.length];
  }

  IconData _getDynamicIcon(String categoryName) {
    final icons = {
      'aptitude': Icons.calculate,
      'reasoning': Icons.psychology,
      'verbal': Icons.language,
      'logical': Icons.lightbulb,
      'technical': Icons.code,
      'general': Icons.public,
      'quantitative': Icons.trending_up,
      'english': Icons.language,
      'math': Icons.functions,
      'programming': Icons.computer,
    };
    final lowerName = categoryName.toLowerCase();
    for (var entry in icons.entries) {
      if (lowerName.contains(entry.key)) {
        return entry.value;
      }
    }
    return Icons.menu_book;
  }

  double _getTitleFontSize(String text) {
    if (text.length > 20) return 14;
    if (text.length > 15) return 15;
    return 16;
  }


  Widget _buildErrorScreen(String errorMessage, TestSeriesProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 20),
            const Text(
              'Unable to load categories',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_book,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),
            const Text(
              'No Categories Available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Check back later for new test series',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}




















// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:test_app/screens/category_screen.dart';
// import '../models/test_series_model.dart';
// import '../provider/test_series_provider.dart';
//
// class TestSeriesScreen extends StatefulWidget {
//   const TestSeriesScreen({super.key});
//
//   @override
//   State<TestSeriesScreen> createState() => _TestSeriesScreenState();
// }
//
// class _TestSeriesScreenState extends State<TestSeriesScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   void _loadData() {
//     final provider = Provider.of<TestSeriesProvider>(context, listen: false);
//     provider.fetchCategories();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFD),
//       body: Consumer<TestSeriesProvider>(
//         builder: (context, provider, child) {
//           if (provider.isLoading) {
//             return _buildLoadingScreen();
//           }
//
//           if (provider.errorMessage != null) {
//             return _buildErrorScreen(provider.errorMessage!, provider);
//           }
//
//           if (provider.categories.isEmpty) {
//             return _buildEmptyState();
//           }
//
//           return RefreshIndicator(
//             onRefresh: () async => _loadData(),
//             child: CustomScrollView(
//               physics: const BouncingScrollPhysics(),
//               slivers: [
//                 // Header Section
//                 SliverAppBar(
//                   expandedHeight: 180,
//                   floating: false,
//                   pinned: true,
//                   flexibleSpace: FlexibleSpaceBar(
//                     background: Container(
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [Colors.blue.shade700, Colors.purple.shade600],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                       ),
//                       child: const Padding(
//                         padding: EdgeInsets.all(20),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.school,
//                               size: 50,
//                               color: Colors.white,
//                             ),
//                             SizedBox(height: 10),
//                             Text(
//                               'Test Series',
//                               style: TextStyle(
//                                 fontSize: 28,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             SizedBox(height: 8),
//                             Text(
//                               'Prepare for your campus placements',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.white70,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 // Categories Count
//                 SliverToBoxAdapter(
//                   child: Padding(
//                     padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
//                     child: Text(
//                       '${provider.categories.length} Categories Available',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.grey.shade600,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 // Categories Grid - Dynamic Layout
//                 SliverPadding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   sliver: SliverGrid(
//                     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 2,
//                       crossAxisSpacing: 12,
//                       mainAxisSpacing: 12,
//                       childAspectRatio: 0.85,
//                     ),
//                     delegate: SliverChildBuilderDelegate(
//                           (context, index) {
//                         final category = provider.categories[index];
//                         return _buildDynamicCategoryCard(category, context);
//                       },
//                       childCount: provider.categories.length,
//                     ),
//                   ),
//                 ),
//
//                 // Footer Space
//                 const SliverToBoxAdapter(
//                   child: SizedBox(height: 30),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildDynamicCategoryCard(Category category, BuildContext context) {
//     // Dynamic color based on category name hash
//     final color = _getColorFromText(category.name);
//
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => CategoryScreen(categoryId: category.id),
//           ),
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             // Background Pattern
//             Positioned(
//               right: -15,
//               top: -15,
//               child: Icon(
//                 Icons.menu_book,
//                 size: 70,
//                 color: color.withOpacity(0.1),
//               ),
//             ),
//
//             // Content
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   // Icon and Title
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: color.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(
//                           _getDynamicIcon(category.name),
//                           size: 28,
//                           color: color,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       // Dynamic Title - handles long text
//                       Text(
//                         category.name,
//                         style: TextStyle(
//                           fontSize: _getTitleFontSize(category.name),
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey.shade800,
//                           height: 1.2,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 6),
//                       // Dynamic Description - handles any text length
//                       Text(
//                         category.description,
//                         style: TextStyle(
//                           fontSize: 11,
//                           color: Colors.grey.shade600,
//                           height: 1.3,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//
//                   // Stats - Dynamic numbers
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       _buildStatChip(
//                         '${category.topics}',
//                         'Topics',
//                         color.withOpacity(0.1),
//                         color,
//                       ),
//                       _buildStatChip(
//                         '${category.questions}',
//                         'Qs',
//                         color.withOpacity(0.1),
//                         color,
//                       ),
//                     ],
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
//   Widget _buildStatChip(String value, String label, Color bgColor, Color textColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(
//         '$value $label',
//         style: TextStyle(
//           fontSize: 10,
//           color: textColor,
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//     );
//   }
//
//   // Dynamic color generation from text
//   Color _getColorFromText(String text) {
//     final colors = [
//       Colors.blue.shade600,
//       Colors.green.shade600,
//       Colors.orange.shade600,
//       Colors.purple.shade600,
//       Colors.red.shade600,
//       Colors.teal.shade600,
//       Colors.indigo.shade600,
//       Colors.pink.shade600,
//     ];
//
//     final hash = text.hashCode;
//     return colors[hash % colors.length];
//   }
//
//   // Dynamic icon based on category name
//   IconData _getDynamicIcon(String categoryName) {
//     final icons = {
//       'aptitude': Icons.calculate,
//       'reasoning': Icons.psychology,
//       'verbal': Icons.language,
//       'logical': Icons.lightbulb,
//       'technical': Icons.code,
//       'general': Icons.public,
//       'quantitative': Icons.trending_up,
//       'english': Icons.language,
//       'math': Icons.functions,
//       'programming': Icons.computer,
//     };
//
//     final lowerName = categoryName.toLowerCase();
//
//     for (var entry in icons.entries) {
//       if (lowerName.contains(entry.key)) {
//         return entry.value;
//       }
//     }
//
//     return Icons.menu_book; // Default icon
//   }
//
//   // Dynamic font size based on text length
//   double _getTitleFontSize(String text) {
//     if (text.length > 20) return 14;
//     if (text.length > 15) return 15;
//     return 16;
//   }
//
//   Widget _buildLoadingScreen() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation(Colors.blue.shade700),
//           ),
//           const SizedBox(height: 20),
//           Text(
//             'Loading Test Series...',
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.grey.shade600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildErrorScreen(String errorMessage, TestSeriesProvider provider) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline,
//               size: 64,
//               color: Colors.red.shade400,
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               'Unable to load categories',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               errorMessage,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey.shade600,
//               ),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _loadData,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue.shade700,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Try Again'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.menu_book,
//               size: 64,
//               color: Colors.grey.shade400,
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               'No Categories Available',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               'Check back later for new test series',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey.shade600,
//               ),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _loadData,
//               child: const Text('Refresh'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }