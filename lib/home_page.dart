import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'course_details_page.dart';
import 'auth_service.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 1. Added _allCourses to store the master list
  List<dynamic> _allCourses = [];
  List<dynamic> _trendingCourses = [];
  List<dynamic> _topRatedCourses = [];
  bool _isLoading = true;
  String _userName = 'Student';

  // 2. Added selected category state
  String _selectedCategory = 'All';

  static const String _baseUrl = "http://192.168.43.37:5001";

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await Future.wait([_fetchCourses(), _fetchUserName()]);
  }

  Future<void> _fetchUserName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final token = await user.getIdToken();

      final response = await http.get(
        Uri.parse("$_baseUrl/api/user/profile"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          _userName = data['name'] ?? user.displayName ?? 'Student';
        });
      } else {
        setState(() {
          _userName = user.displayName ?? 'Student';
        });
      }
    } catch (e) {
      debugPrint("Failed to fetch user name: $e");
    }
  }

  Future<void> _fetchCourses() async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final response = await http.get(
        Uri.parse("$_baseUrl/api/courses"),
        headers: await authService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final courses = data['data'] ?? [];
        if (mounted) {
          setState(() {
            _allCourses = courses; // Store the original data
            _updateFilteredLists();
            _isLoading = false;
          });
        }
      } else {
        _useMockCourses();
      }
    } catch (e) {
      debugPrint("Failed to fetch courses: $e");
      _useMockCourses();
    }
  }

  // 3. Logic to filter courses based on category
  void _updateFilteredLists() {
    List<dynamic> source = _allCourses;

    if (_selectedCategory != 'All') {
      source = _allCourses.where((course) {
        // Ensure your backend returns a 'category' field in lower or matching case
        return course['stream'].toString().toLowerCase() ==
            _selectedCategory.toLowerCase();
      }).toList();
    }

    setState(() {
      _trendingCourses = source.take(4).toList();
      _topRatedCourses = source.reversed.take(4).toList();
    });
  }

  void _useMockCourses() {
    final mock = [
      {
        'title': 'Flutter Mastery',
        'instructor': 'Rahul Sharma',
        'rating': '4.8',
        'students': '2.1k',
        'color': 0xFF6200EA,
        'stream': 'Science', // Added category to mock data
      },
      {
        'title': 'Python for Beginners',
        'instructor': 'Priya Singh',
        'rating': '4.7',
        'students': '5.3k',
        'color': 0xFF00897B,
        'stream': 'Science',
      },
      {
        'title': 'Business Studies',
        'instructor': 'Amit Kumar',
        'rating': '4.9',
        'students': '3.8k',
        'color': 0xFFE91E63,
        'stream': 'Commerce',
      },
      {
        'title': 'History of India',
        'instructor': 'Dr. Meena Rao',
        'rating': '4.6',
        'students': '9.2k',
        'color': 0xFF1565C0,
        'stream': 'Arts',
      },
    ];
    if (mounted) {
      setState(() {
        _allCourses = mock;
        _updateFilteredLists();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                _buildHeroSlider(context),
                _buildCategories(),
                _buildSectionTitle(context, 'Trending Now'),
                _isLoading
                    ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
                    : _trendingCourses.isEmpty
                    ? _buildEmptyState()
                    : _buildHorizontalContentList(context, _trendingCourses),
                _buildQuickResume(context),
                _buildSectionTitle(context, 'Top Rated'),
                _isLoading
                    ? const SizedBox()
                    : _topRatedCourses.isEmpty
                    ? const SizedBox()
                    : _buildHorizontalContentList(context, _topRatedCourses),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // UI for when no courses match the filter
  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Text(
          "No courses found in this category.",
          style: TextStyle(color: Colors.white54),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $_userName!',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'What would you like to learn today?',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              size: 28,
              color: Colors.white70,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSlider(BuildContext context) {
    return Container(
      height: 160,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF4D6D), Color(0xFF6200EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Class 11 & 12 Special',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Learn Smarter,\nScore Higher!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: Icon(
              Icons.school,
              size: 60,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }

  // 4. Modified Categories to be interactive
  Widget _buildCategories() {
    final categories = [
      {'icon': Icons.grid_view, 'name': 'All'},
      {'icon': Icons.science, 'name': 'Science'},
      {'icon': Icons.menu_book, 'name': 'Commerce'},
      {'icon': Icons.public, 'name': 'Arts'},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final categoryName = categories[index]['name'] as String;
            final isSelected = _selectedCategory == categoryName;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = categoryName;
                  _updateFilteredLists();
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 12.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF6200EA) : Colors.white10,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.white24,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      categories[index]['icon'] as IconData,
                      size: 18,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      categoryName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          TextButton(
            onPressed: () {
              // Reset filter when "See All" is pressed
              setState(() {
                _selectedCategory = 'All';
                _updateFilteredLists();
              });
            },
            child: const Text(
              'See All',
              style: TextStyle(color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalContentList(
      BuildContext context,
      List<dynamic> courses,
      ) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];
          final title = course['title'] ?? 'Untitled Course';
          final instructor = course['instructor'] ?? 'Instructor';
          final rating = course['avgRating']?.toString() ?? '4.5';
          final students = course['enrolledCount']?.toString() ?? '0';
          //final colorInt = course['color'] as int? ?? 0xFF6200EA;

          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CourseDetailsPage(course: course),
              ),
            ),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 16.0),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 100,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        // 🔹 IMAGE (perfect fill)
                        if (course['thumbnail'] != null &&
                            course['thumbnail'].toString().isNotEmpty)
                          Positioned.fill(
                            child: Image.network(
                              course['thumbnail'],
                              fit: BoxFit.cover,

                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                );
                              },

                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.white10,
                                  child: const Center(
                                    child: Icon(
                                      Icons.play_circle_fill,
                                      color: Colors.white38,
                                      size: 40,
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        else
                          Container(
                            color: Colors.white10,
                            child: const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                color: Colors.white38,
                                size: 40,
                              ),
                            ),
                          ),

                        // 🔥 OPTIONAL: dark overlay for better text visibility
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.4),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          instructor,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 14,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              students.isNotEmpty
                                  ? '$rating ($students)'
                                  : rating,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF6200EA,
                            ).withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(
                                0xFF6200EA,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: const Text(
                            'Get Enrolled',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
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
        },
      ),
    );
  }

  Widget _buildQuickResume(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            height: 60,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.code, color: Colors.white54),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Continue Learning',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const Text(
                  'Physics - Class 12',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: 0.6,
                  backgroundColor: Colors.white12,
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: Icon(
              Icons.play_circle_fill,
              size: 40,
              color: Theme.of(context).primaryColor,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}