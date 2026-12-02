import 'package:flutter/material.dart';
import 'video_player_page.dart';
import 'pdf_viewer_page.dart';

class CourseDetailsPage extends StatefulWidget {
  final dynamic course;

  const CourseDetailsPage({super.key, required this.course});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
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
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(context),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCourseHeader(),
                    const SizedBox(height: 24),
                    _buildCurriculum(context),
                    const SizedBox(height: 24),
                    _buildInstructorBio(),
                    const SizedBox(height: 24),
                    _buildReviews(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildStickyFooter(context),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    final String? thumbnail = widget.course['thumbnail'];

    return SliverAppBar(
      expandedHeight: 240.0,
      pinned: true,
      backgroundColor: const Color(0xFF0F0C29),
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            thumbnail != null && thumbnail.isNotEmpty
                ? Image.network(thumbnail, fit: BoxFit.cover)
                : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6200EA), Color(0xFF302B63)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Container(color: Colors.black.withAlpha(50)), // Updated opacity
            Center(
              child: IconButton(
                icon: const Icon(
                  Icons.play_circle_fill,
                  size: 64,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VideoPlayerPage(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.course['title'] ?? 'Full Stack Development',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.course['description'] ??
              'Master the art of building modern web and mobile applications from scratch.',
          style: const TextStyle(fontSize: 16, color: Colors.white54),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 20),
            Text(
              ' ${widget.course['rating'] ?? '4.8'}  •  ',
              style: const TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.course['level'] ?? 'Beginner to Expert',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurriculum(BuildContext context) {
    // Agar API se modules nahi mil rahe toh ye MOCK DATA dikhayega
    final List modules =
    (widget.course['modules'] != null &&
        widget.course['modules'].isNotEmpty)
        ? widget.course['modules']
        : [
      {
        'title': 'Module 1: Getting Started',
        'lessons': [
          {
            'title': 'Introduction to Flutter',
            'isLocked': false,
            'type': 'video',
            'duration': '10:00',
          },
          {
            'title': 'Setting up the Environment',
            'isLocked': false,
            'type': 'pdf',
            'url': 'sample.pdf',
          },
        ],
      },
      {
        'title': 'Module 2: Advanced Concepts',
        'lessons': [
          {
            'title': 'State Management (Provider)',
            'isLocked': true,
            'type': 'video',
            'duration': '25:00',
          },
          {
            'title': 'Working with APIs',
            'isLocked': true,
            'type': 'video',
            'duration': '30:00',
          },
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Curriculum',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: modules.length,
            itemBuilder: (listContext, index) {
              final module = modules[index];
              final lessons = (module['lessons'] as List?) ?? [];

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: ExpansionTile(
                  collapsedIconColor: Colors.white54,
                  iconColor: Colors.white,
                  title: Text(
                    module['title'] ?? 'Module ${index + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  children: lessons.map((lesson) {
                    final bool isLocked = lesson['isLocked'] ?? false;
                    final bool isPdf = lesson['type'] == 'pdf';

                    return ListTile(
                      onTap: () {
                        if (!isLocked) {
                          if (isPdf) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PdfViewerPage(
                                  title: lesson['title'] ?? "Document",
                                  pdfUrl: lesson['url'] ?? "",
                                ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const VideoPlayerPage(),
                              ),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Enroll to unlock this lesson"),
                            ),
                          );
                        }
                      },
                      leading: Icon(
                        isLocked
                            ? Icons.lock
                            : (isPdf
                            ? Icons.picture_as_pdf
                            : Icons.play_circle_outline),
                        color: isLocked
                            ? Colors.white38
                            : (isPdf ? Colors.redAccent : Colors.greenAccent),
                        size: 20,
                      ),
                      title: Text(
                        lesson['title'] ?? 'Untitled Lesson',
                        style: TextStyle(
                          fontSize: 14,
                          color: isLocked ? Colors.white54 : Colors.white,
                        ),
                      ),
                      trailing: Text(
                        lesson['duration'] ?? '',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInstructorBio() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        radius: 25,
        backgroundColor: Color(0xFF6200EA),
        child: Icon(Icons.person, color: Colors.white, size: 30),
      ),
      title: Text(
        widget.course['instructor'] ?? 'John Doe',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: const Text(
        'Expert Full Stack Developer',
        style: TextStyle(color: Colors.white54),
      ),
    );
  }

  Widget _buildReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reviews',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Total Reviews: ${widget.course['reviewCount'] ?? '124'}',
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildStickyFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1A1730),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6200EA),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
        ),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Enrolling in course...")),
          );
        },
        child: const Text(
          'ENROLL NOW',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}