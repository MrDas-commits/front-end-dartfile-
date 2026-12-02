import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'course_details_page.dart';
import 'package:provider/provider.dart';
import 'filter_provider.dart';
import 'auth_service.dart';

class CourseListingPage extends StatefulWidget {
  const CourseListingPage({super.key});

  @override
  State<CourseListingPage> createState() => _CourseListingPageState();
}

class _CourseListingPageState extends State<CourseListingPage> {
  String _selectedFilter = 'All';
  String _searchQuery = "";
  List<dynamic> _courses = [];
  bool _isLoading = true;

  // Controller to handle the text input
  final TextEditingController _searchController = TextEditingController();

  static const String _baseUrl = "http://192.168.43.37:5001";

  @override
  void initState() {
    super.initState();
    _fetchCourses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCourses() async {
    setState(() => _isLoading = true);

    try {
      final authService = AuthService();
      final response = await http.get(
        Uri.parse("$_baseUrl/api/courses"),
        headers: await authService.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final courses = data['data'] ?? [];

        if (mounted) {
          setState(() {
            _courses = courses;
            _isLoading = false;
          });
        }
      } else {
        _useMockCourses();
      }
    } catch (e) {
      _useMockCourses();
    }
  }

  void _useMockCourses() {
    final mock = [
      {
        'title': 'Complete Web Design',
        'instructor': 'Sarah Williams',
        'rating': '4.9',
        'price': 'Free',
        'level': 'Beginner',
        'type': 'Free',
      },
    ];

    if (mounted) {
      setState(() {
        _courses = mock;
        _isLoading = false;
      });
    }
  }

  Widget _buildFilterBar() {
    final filters = ['All', 'Free', 'Paid', 'Beginner', 'Expert'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              labelStyle: TextStyle(
                color: Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              selectedColor: const Color(0xFF6200EA),
              backgroundColor: Colors.black,
              side: BorderSide(
                color: isSelected ? Colors.transparent : Colors.white12,
              ),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //Access the global category filter from Provider
    final globalCategory = Provider.of<FilterProvider>(
      context,
    ).selectedCategory;
    //logic to filter using Global, local and search filter
    final filteredCourses = _courses.where((course) {
      final title = course['title']?.toString().toLowerCase() ?? '';
      final category = course['category']?.toString() ?? '';
      final level = course['level']?.toString() ?? '';
      final type = (course['price'] == 0 || course['price'] == 'Free')
          ? 'Free'
          : 'Paid';

      // Check if matches global category[cite: 3]
      bool matchesGlobal =
          globalCategory == 'All' ||
              category.toLowerCase() == globalCategory.toLowerCase();

      // Check if matches local filter (ChoiceChips)[cite: 3]
      bool matchesLocal =
          _selectedFilter == 'All' ||
              level == _selectedFilter ||
              type == _selectedFilter;

      // Check if matches search query
      bool matchesSearch = title.contains(_searchQuery.toLowerCase());

      return matchesGlobal && matchesLocal && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        // Search Bar in the Title [Modified from cite: 3]
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: const InputDecoration(
              hintText: "Search courses...",
              hintStyle: TextStyle(color: Colors.white54),
              prefixIcon: Icon(Icons.search, color: Colors.white54, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        actions: [
          if (globalCategory != 'All' || _searchQuery.isNotEmpty)
            TextButton(
              onPressed: () {
                Provider.of<FilterProvider>(context, listen: false).reset();
                _searchController.clear();
                setState(() => _searchQuery = "");
              },
              child: const Text(
                'Reset',
                style: TextStyle(color: Colors.white54),
              ),
            ),
        ],
      ),

      body: Column(
        children: [
          _buildFilterBar(),

          ///  PULL TO REFRESH STARTS HERE
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchCourses,

              child: _isLoading
                  ? ListView(
                children: const [
                  SizedBox(height: 250),
                  Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF6200EA),
                    ),
                  ),
                ],
              )
                  : filteredCourses.isEmpty
                  ? ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Text(
                      'No courses found',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                ],
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredCourses.length,
                itemBuilder: (context, index) {
                  final course = filteredCourses[index];
                  return _buildCourseCard(course);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(dynamic course) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CourseDetailsPage(course: course)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child:
              (course['thumbnail'] != null &&
                  course['thumbnail'].toString().isNotEmpty)
                  ? Image.network(
                course['thumbnail'],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.play_lesson,
                  color: Colors.white38,
                  size: 40,
                ),
              )
                  : const Icon(
                Icons.play_lesson,
                color: Colors.white38,
                size: 40,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course['title'] ?? 'Title',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    course['instructor'] ?? '',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(
                        ' ${course['rating'] ?? '0'}  • ',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        course['price'] ?? 'Free',
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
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
}