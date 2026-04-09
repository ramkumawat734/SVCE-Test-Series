import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:test_app/screens/category_screen.dart';
import 'package:test_app/screens/profile_section.dart';
import 'package:test_app/screens/progress_page.dart';
import 'package:test_app/screens/test_series_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Screens for bottom navigation
  final List<Widget> _screens = [
    const HomeContentScreen(),
    const TestSeriesScreen(),
    ProgressPage(),
    ProfileScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Exit app on back press
        SystemNavigator.pop();
        return false; // Prevents default back navigation
      },
      child: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.quiz),
              label: 'Tests',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics),
              label: 'Progress',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeContentScreen extends StatefulWidget {
  const HomeContentScreen({super.key});

  @override
  State<HomeContentScreen> createState() => _HomeContentScreenState();
}

class _HomeContentScreenState extends State<HomeContentScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // App Bar with Animation and no back arrow
          SliverAppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.white,
            elevation: 2,
            title: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Image(
                    image: AssetImage('assets/images/svce.png'),
                    width: 80,
                    height: 80,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "SVCE Test Series",
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.notifications_none, color: Colors.blue[700]),
                onPressed: () {},
              ),
            ],
            floating: true,
            snap: true,
          ),

          // Hero Section with Fade Animation
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _buildHeroSection(context),
            ),
          ),

          // Quick Stats with Card Elevation
          SliverToBoxAdapter(child: _buildQuickStats(context)),

          // Categories Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
              child: const Text(
                "Practice by Category",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          // Test Categories with Scroll Effect
          SliverToBoxAdapter(child: _buildTestCategoriesSection(context)),

          // Features Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
              child: const Text(
                "Why Choose SVCE?",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          // Features Section with Hover Effect
          SliverToBoxAdapter(child: _buildFeaturesSection()),

          // Footer with Gradient
          SliverToBoxAdapter(child: _buildFooter()),
        ],
        physics: const BouncingScrollPhysics(),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[900]!, Colors.blue[500]!],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            "Welcome to SVCE Test Series",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "India's #1 free aptitude test platform with 25,000+ practice questions for campus placements and competitive exams",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 15,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/test-series');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue[900],
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'Start Free Trial',
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/demo');
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withOpacity(0.8)),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'View Demo',
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              'CAT Prep',
              'Bank PO',
              'Campus Placements',
              'GMAT',
            ].map((tag) => Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.white.withOpacity(0.1)
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Text(
                tag,
                style: const TextStyle(
                  fontFamily: "Poppins",
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }


  Widget _buildQuickStats(BuildContext context) {
    final stats = [
      {
        'number': '25K+',
        'label': 'Questions',
        'icon': Icons.help_outline,
        'color': Colors.blue[700]
      },
      {
        'number': '98%',
        'label': 'Accuracy',
        'icon': Icons.check_circle,
        'color': Colors.green[700]
      },
      {
        'number': '10K+',
        'label': 'Students',
        'icon': Icons.people,
        'color': Colors.orange[700]
      },
      {
        'number': '500+',
        'label': 'Tests',
        'icon': Icons.assignment,
        'color': Colors.purple[700]
      },
    ];

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[100]!],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: stats.map((stat) {
          return GestureDetector(
            onTap: () {
              // Add tap action (e.g., show details)
            },
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        stat['color'] as Color,
                        (stat['color'] as Color).withOpacity(0.7)
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (stat['color'] as Color).withOpacity(0.3),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    stat['icon'] as IconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stat['number'] as String,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stat['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTestCategoriesSection(BuildContext context) {
    final testCategories = [
      {
        'icon': Icons.calculate,
        'title': 'Quantitative Aptitude',
        'topics': "All topics",
        'color': Colors.blue[700],
        'progress': 0.7,
        "categoryId":"8583ca70-3226-4488-8d61-c52772e28c8d"
      },
      {
        'icon': Icons.psychology,
        'title': 'Logical Reasoning',
        'topics': "All topics",
        'color': Colors.purple[700],
        'progress': 0.4,
        "categoryId":"ab5756d0-14ef-4d87-a87a-71d67d483f73"
      },
      {
        'icon': Icons.language,
        'title': 'Verbal Ability',
        'topics': "All topics",
        'color': Colors.green[700],
        'progress': 0.6,
        "categoryId":"69ad6306-896c-449f-9541-9799e0892282"
      },
      {
        'icon': Icons.timer,
        'title': 'Time Management',
        'topics': "All topics",
        'color': Colors.orange[700],
        'progress': 0.3,
        "categoryId":""
      }
    ];

    return SizedBox(
      height: 220, // Increased height for better visibility
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: testCategories.length,
        itemBuilder: (context, index) {
          final category = testCategories[index];
          final width = MediaQuery
              .of(context)
              .size
              .width * 0.75;

          return GestureDetector(
            onTap: () {
              // Navigate to category details
           //   Navigator.push(context, MaterialPageRoute(builder: (context)=>CategoryScreen(categoryId: )));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: width,
              margin: const EdgeInsets.only(right: 15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    category['color'] as Color,
                    (category['color'] as Color).withOpacity(0.7)
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (category['color'] as Color).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        category['icon'] as IconData,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      category['title'] as String,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${category['topics']} topics',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 15),
                    LinearProgressIndicator(
                      value: category['progress'] as double,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>CategoryScreen(categoryId: category['categoryId'].toString())));
                        },
                        child: const Text(
                          'Practice Now',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturesSection() {
    final features = [
      {
        'icon': Icons.analytics,
        'title': 'Detailed Performance Analysis',
        'description': 'Get section-wise breakdowns and improvement suggestions'
      },
      {
        'icon': Icons.timer,
        'title': 'Real Exam Simulation',
        'description': 'Timed tests with negative marking like actual exams'
      },
      {
        'icon': Icons.trending_up,
        'title': 'Adaptive Learning Path',
        'description': 'Personalized recommendations based on your performance'
      },
      {
        'icon': Icons.school,
        'title': 'Expert-Curated Content',
        'description': 'Questions designed by IIT/IIM alumni with 10+ years experience'
      },
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: features.map((feature) {
          return GestureDetector(
            onTap: () {
              // Add feature detail action
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white, Colors.grey[50]!],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[100]!, Colors.blue[50]!],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    feature['icon'] as IconData,
                    color: Colors.blue[700],
                  ),
                ),
                title: Text(
                  feature['title'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  feature['description'] as String,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
                trailing: const Icon(
                    Icons.arrow_forward_ios, size: 16, color: Colors.blue),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey[100]!, Colors.white],
        ),
      ),
      child: Column(
        children: [
          Text(
            'Start your preparation today',
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Join thousands of students who have aced their exams with SVCE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Poppins",
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Navigate to TestSeriesScreen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TestSeriesScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[900],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
            ),
            child: const Text(
              'Get Started Now',
              style: TextStyle(
                fontFamily: "Poppins",
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.grey),
          const SizedBox(height: 10),
          const Text(
            '© 2025 SVCE Test Series. All rights reserved.',
            style: TextStyle(
              fontFamily: "Poppins",
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

}
// Placeholder screens for navigation



