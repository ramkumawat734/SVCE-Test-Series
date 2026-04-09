// widgets/topic_card.dart
import 'package:flutter/material.dart';
import 'package:test_app/screens/test_screen.dart';
import '../models/topic_model.dart';

class TopicCard extends StatelessWidget {
  final Topic topic;
  final String categoryId;

  const TopicCard({
    Key? key,
    required this.topic,
    required this.categoryId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
             
        },
        child: Padding(
          padding: const EdgeInsets.only(left: 10,top: 10,right: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Topic name and badge - Improved layout to prevent overflow
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      topic.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Topic',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),



              // Description
              Text(
                topic.description,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),



              // Stats row - Made more responsive
              LayoutBuilder(
                builder: (context, constraints) {
                  final isSmallScreen = constraints.maxWidth < 280;

                  return Row(
                    children: [
                      // Questions count
                      Expanded(
                        child: _buildStatItem(
                          icon: Icons.quiz_outlined,
                          value: '${topic.questions}',
                          label: isSmallScreen ? 'Ques' : 'Questions',
                          isSmall: isSmallScreen,
                        ),
                      ),

                      // Vertical divider
                      Container(
                        width: 1,
                        height: 24,
                        color: Colors.grey.shade300,
                      ),

                      // Levels info
                      Expanded(
                        child: _buildStatItem(
                          icon: Icons.bar_chart_outlined,
                          value: '3',
                          label: isSmallScreen ? 'Lvls' : 'Levels',
                          isSmall: isSmallScreen,
                        ),
                      ),

                      // Vertical divider
                      Container(
                        width: 1,
                        height: 24,
                        color: Colors.grey.shade300,
                      ),

                      // Time estimate
                      Expanded(
                        child: _buildStatItem(
                          icon: Icons.access_time_outlined,
                          value: '${(topic.questions * 2).ceil()}',
                          label: isSmallScreen ? 'Min' : 'Mins',
                          isSmall: isSmallScreen,
                        ),
                      ),
                    ],
                  );
                },
              ),





              // Container(
              //   decoration: BoxDecoration(
              //     color: Colors.blueAccent,
              //     borderRadius: BorderRadius.circular(10),
              //   ),
              //   padding: EdgeInsets.all(10),
              //
              //   height: 35,
              //   width: MediaQuery.of(context).size.width,
              //   child: Center(child: Text("Start Practice",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),)),
              // )



              //Start practice button - Fixed to prevent overflow
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: double.infinity, // Ensure full width
                ),
                child: ElevatedButton(
                  onPressed: () {
                    // Navigator.pushNamed(
                    //   context,
                    //   '/topic',
                    //   arguments: {
                    //     'categoryId': categoryId,
                    //     'topicId': topic.id,
                    //   },
                    // );
                    
                    Navigator.push(context,MaterialPageRoute(builder: (context)=>TestScreen(topicId: topic.id)));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: const Text(
                      'Start Practice',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required bool isSmall,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: isSmall ? 12 : 14,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: isSmall ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: isSmall ? 9 : 10,
              color: Colors.grey.shade600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}