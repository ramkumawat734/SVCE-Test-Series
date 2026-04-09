// screens/category_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_app/screens/topic_card.dart';
import '../provider/category_provider.dart';
import '../widgets/custom_loading_widget.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryId;

  const CategoryScreen({
    Key? key,
    required this.categoryId,
  }) : super(key: key);

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryProvider>(context, listen: false)
          .fetchCategoryAndTopics(widget.categoryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<CategoryProvider>(
        builder: (context, categoryProvider, child) {
          if (categoryProvider.loading) {
            return const CustomLoadingWidget(message: 'Loading Test Series...');
          }

          if (categoryProvider.error != null ||
              categoryProvider.categoryDetails == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Category Not Found',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              // Header with gradient
              SliverAppBar(
                expandedHeight: 180,
                automaticallyImplyLeading: true, // ✅ back arrow show hoga
                pinned: true, // scroll ke baad bhi chipka rahe
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          categoryProvider.categoryDetails!.name,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          categoryProvider.categoryDetails!.description,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Topics section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Choose Your Topic',
                        style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select a topic to start practicing. Each topic contains multiple test sets.',
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            height: 1.4),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Topics grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      return TopicCard(
                        topic: categoryProvider.topics[index],
                        categoryId: widget.categoryId,
                      );
                    },
                    childCount: categoryProvider.topics.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

















// screens/category_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:test_app/screens/topic_card.dart';
//import '../provider/category_provider.dart';
// import '../widgets/custom_loading_widget.dart';
//
//
// class CategoryScreen extends StatefulWidget {
//   final String categoryId;
//
//   const CategoryScreen({
//     Key? key,
//     required this.categoryId,
//   }) : super(key: key);
//
//   @override
//   State<CategoryScreen> createState() => _CategoryScreenState();
// }
//
// class _CategoryScreenState extends State<CategoryScreen> {
//
//
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<CategoryProvider>(context, listen: false)
//           .fetchCategoryAndTopics(widget.categoryId);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Consumer<CategoryProvider>(
//         builder: (context, categoryProvider, child) {
//           if (categoryProvider.loading) {
//             return const CustomLoadingWidget(message: 'Loading Test Series...');
//           }
//
//           if (categoryProvider.error != null || categoryProvider.categoryDetails == null) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(
//                     Icons.error_outline,
//                     size: 64,
//                     color: Colors.grey,
//                   ),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'Category Not Found',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 16),
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text('Back to Test Series'),
//                   ),
//                 ],
//               ),
//             );
//           }
//
//           return CustomScrollView(
//             slivers: [
//               // Header with gradient
//               SliverAppBar(
//                 expandedHeight: 180,
//                 flexibleSpace: FlexibleSpaceBar(
//                   background: Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [
//                           Theme.of(context).colorScheme.primary,
//                           Theme.of(context).colorScheme.secondary,
//                         ],
//                         begin: Alignment.centerLeft,
//                         end: Alignment.centerRight,
//                       ),
//                     ),
//                     padding: const EdgeInsets.all(24),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [ // FIXED: Changed {} to []
//                         Text(
//                           categoryProvider.categoryDetails!.name,
//                           style: const TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                           textAlign: TextAlign.center,
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         const SizedBox(height: 12),
//                         Text(
//                           categoryProvider.categoryDetails!.description,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             color: Colors.white70,
//                           ),
//                           textAlign: TextAlign.center,
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ], // FIXED: Changed } to ]
//                     ),
//                   ),
//                 ),
//                 // NORMAL BACK ARROW WITH WHITE COLOR
//                 leading: GestureDetector(
//                       onTap: (){
//                         Navigator.pop(context);
//                       },
//                     child: Icon(Icons.arrow_back,color: Colors.white,))
//                 // Padding(
//                 //   padding: const EdgeInsets.only(left: 8.0),
//                 //   child: IconButton(
//                 //     icon: const Icon(Icons.arrow_back, size: 24, color: Colors.white), // Normal arrow_back icon
//                 //     onPressed: () => Navigator.pop(context),
//                 //     style: IconButton.styleFrom(
//                 //       backgroundColor: Colors.white.withOpacity(0.2),
//                 //       shape: RoundedRectangleBorder(
//                 //         borderRadius: BorderRadius.circular(10),
//                 //       ),
//                 //       padding: const EdgeInsets.all(6),
//                 //     ),
//                 //   ),
//                 // ),
//               ),
//
//               // Topics section
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.all(24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Choose Your Topic',
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Select a topic to start practicing. Each topic contains multiple test sets.',
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey.shade600,
//                           height: 1.4,
//                         ),
//                       ),
//                       const SizedBox(height: 24),
//                     ],
//                   ),
//                 ),
//               ),
//
//               // Topics grid
//               SliverPadding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 sliver: SliverGrid(
//                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 2,
//                     crossAxisSpacing: 16,
//                     mainAxisSpacing: 16,
//                     childAspectRatio: 0.85,
//                   ),
//                   delegate: SliverChildBuilderDelegate(
//                         (context, index) {
//                       return TopicCard(
//                         topic: categoryProvider.topics[index],
//                         categoryId: widget.categoryId,
//                       );
//                     },
//                     childCount: categoryProvider.topics.length,
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }