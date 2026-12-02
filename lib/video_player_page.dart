import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

enum VideoAccessType { free, premium }

class LessonVideo {
  final String id;
  final String title;
  final String duration;
  final String videoUrl;
  final VideoAccessType accessType;
  final double watchProgress; // 0.0 – 1.0
  final String? thumbnailAsset; // optional local/network thumb

  const LessonVideo({
    required this.id,
    required this.title,
    required this.duration,
    required this.videoUrl,
    this.accessType = VideoAccessType.premium,
    this.watchProgress = 0.0,
    this.thumbnailAsset,
  });

  bool get isFree => accessType == VideoAccessType.free;
}

// ---------------------------------------------------------------------------
// Sample course data (replace with your API / provider)
// ---------------------------------------------------------------------------

final List<LessonVideo> kCourseVideos = [
  LessonVideo(
    id: 'v1',
    title: '1. Introduction to UI Design',
    duration: '12m 30s',
    videoUrl:
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
    accessType: VideoAccessType.free,
    watchProgress: 1.0,
  ),
  LessonVideo(
    id: 'v2',
    title: '2. Design Principles & Visual Hierarchy',
    duration: '18m 05s',
    videoUrl:
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    watchProgress: 0.45,
  ),
  LessonVideo(
    id: 'v3',
    title: '3. Typography Fundamentals',
    duration: '22m 10s',
    videoUrl:
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    watchProgress: 0.0,
  ),
  LessonVideo(
    id: 'v4',
    title: '4. Color Theory for Designers',
    duration: '19m 55s',
    videoUrl:
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    watchProgress: 0.0,
  ),
  LessonVideo(
    id: 'v5',
    title: '5. Layout & Grid Systems',
    duration: '25m 00s',
    videoUrl:
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    watchProgress: 0.0,
  ),
  LessonVideo(
    id: 'v6',
    title: '6. Component Design in Figma',
    duration: '30m 20s',
    videoUrl:
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/SubaruOutbackOnStreetAndDirt.mp4',
    watchProgress: 0.0,
  ),
];

// ---------------------------------------------------------------------------
// Page widget
// ---------------------------------------------------------------------------

class VideoPlayerPage extends StatefulWidget {
  /// Pass [hasPurchased] = true once your auth/purchase logic confirms access.
  const VideoPlayerPage({super.key, this.hasPurchased = false});

  final bool hasPurchased;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage>
    with SingleTickerProviderStateMixin {
  // ── video player ──────────────────────────────────────────────────────────
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isDisposed = false;
  bool _isLoadingVideo = false;

  // ── tabs ──────────────────────────────────────────────────────────────────
  late TabController _tabController;

  // ── lesson state ──────────────────────────────────────────────────────────
  int _currentIndex = 0;

  // ── purchase state (driven by widget.hasPurchased for now) ────────────────
  late bool _hasPurchased;

  // ── colors ───────────────────────────────────────────────────────────────
  static const Color _primary = Color(0xFF6C47FF);
  static const Color _primaryDark = Color(0xFF4B2FD6);
  static const Color _surface = Color(0xFF1C1C2E);
  static const Color _cardBg = Color(0xFF252540);
  static const Color _textPrimary = Color(0xFFECEAFF);
  static const Color _textSecondary = Color(0xFF9492B8);
  static const Color _locked = Color(0xFF44425E);
  static const Color _freeTag = Color(0xFF00C896);

  @override
  void initState() {
    super.initState();
    _hasPurchased = widget.hasPurchased;
    _tabController = TabController(length: 4, vsync: this);
    _loadVideo(kCourseVideos[_currentIndex]);
  }

  // ── video loading ─────────────────────────────────────────────────────────

  Future<void> _loadVideo(LessonVideo lesson) async {
    if (_isDisposed) return;
    setState(() => _isLoadingVideo = true);

    // Dispose previous controllers safely
    _chewieController?.dispose();
    _chewieController = null;
    try {
      await _videoPlayerController.dispose();
    } catch (_) {}

    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(lesson.videoUrl),
    );

    try {
      await _videoPlayerController.initialize();
    } catch (e) {
      debugPrint('Video player init error: $e');
      if (!_isDisposed && mounted) setState(() => _isLoadingVideo = false);
      return;
    }

    if (_isDisposed || !mounted) return;

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      aspectRatio: 16 / 9,
      allowPlaybackSpeedChanging: true,
      additionalOptions: (ctx) => [
        OptionItem(
          onTap: (_) => debugPrint('Quality toggled'),
          iconData: Icons.high_quality,
          title: 'Quality',
        ),
      ],
      materialProgressColors: ChewieProgressColors(
        playedColor: _primary,
        handleColor: _primaryDark,
        backgroundColor: Colors.white12,
        bufferedColor: Colors.white24,
      ),
    );

    if (!_isDisposed && mounted) {
      setState(() => _isLoadingVideo = false);
    }
  }

  void _selectLesson(int index) {
    final lesson = kCourseVideos[index];
    final canPlay = lesson.isFree || _hasPurchased;
    if (!canPlay) {
      _showPurchaseDialog();
      return;
    }
    setState(() => _currentIndex = index);
    _loadVideo(lesson);
  }

  void _showPurchaseDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PurchaseSheet(
        primaryColor: _primary,
        onPurchase: () {
          setState(() => _hasPurchased = true);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final current = kCourseVideos[_currentIndex];

    return Scaffold(
      backgroundColor: _surface,
      appBar: _buildAppBar(current),
      body: Column(
        children: [
          _buildVideoPlayer(),
          if (!_hasPurchased) _buildPurchaseBanner(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLessonsTab(),
                _buildResourcesTab(),
                _buildNotesTab(),
                _buildQnaTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(LessonVideo current) {
    return AppBar(
      backgroundColor: _surface,
      elevation: 0,
      iconTheme: const IconThemeData(color: _textPrimary),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            current.title,
            style: const TextStyle(
              fontSize: 14,
              color: _textPrimary,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'UI Design Masterclass',
            style: TextStyle(fontSize: 11, color: _textSecondary),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () {},
          tooltip: 'Share',
        ),
      ],
    );
  }

  Widget _buildVideoPlayer() {
    final isReady = !_isLoadingVideo &&
        _chewieController != null &&
        _chewieController!.videoPlayerController.value.isInitialized;

    return Container(
      height: MediaQuery.of(context).size.width * (9 / 16),
      color: Colors.black,
      child: isReady
          ? Chewie(controller: _chewieController!)
          : Center(
        child: _isLoadingVideo
            ? const CircularProgressIndicator(color: _primary)
            : const Icon(Icons.play_circle_outline,
            color: Colors.white38, size: 64),
      ),
    );
  }

  Widget _buildPurchaseBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: _primary.withOpacity(0.15),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: _primary, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Purchase this course to unlock all videos.',
              style: TextStyle(color: _textPrimary, fontSize: 12),
            ),
          ),
          GestureDetector(
            onTap: _showPurchaseDialog,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Enroll',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: _cardBg,
      child: TabBar(
        controller: _tabController,
        labelColor: _primary,
        unselectedLabelColor: _textSecondary,
        indicatorColor: _primary,
        indicatorWeight: 3,
        labelStyle:
        const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: 'Lessons'),
          Tab(text: 'Resources'),
          Tab(text: 'Notes'),
          Tab(text: 'Q&A'),
        ],
      ),
    );
  }

  // ── Lessons Tab ───────────────────────────────────────────────────────────

  Widget _buildLessonsTab() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: kCourseVideos.length,
      itemBuilder: (context, index) {
        final lesson = kCourseVideos[index];
        final canPlay = lesson.isFree || _hasPurchased;
        final isCurrent = index == _currentIndex;

        return _LessonTile(
          lesson: lesson,
          index: index,
          isCurrent: isCurrent,
          canPlay: canPlay,
          hasPurchased: _hasPurchased,
          primaryColor: _primary,
          freeTagColor: _freeTag,
          lockedColor: _locked,
          onTap: () => _selectLesson(index),
        );
      },
    );
  }

  // ── Resources Tab ─────────────────────────────────────────────────────────

  Widget _buildResourcesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ResourceTile(
          icon: Icons.picture_as_pdf,
          iconColor: Colors.redAccent,
          title: 'Course Syllabus & Cheatsheet',
          subtitle: 'PDF · 2.3 MB',
          trailingIcon: Icons.download_rounded,
          locked: !_hasPurchased,
          onTap: _hasPurchased ? () {} : _showPurchaseDialog,
        ),
        const SizedBox(height: 8),
        _ResourceTile(
          icon: Icons.design_services,
          iconColor: Colors.blue,
          title: 'Figma Community File',
          subtitle: 'External link',
          trailingIcon: Icons.open_in_new,
          locked: !_hasPurchased,
          onTap: _hasPurchased ? () {} : _showPurchaseDialog,
        ),
        const SizedBox(height: 8),
        _ResourceTile(
          icon: Icons.description_outlined,
          iconColor: Colors.orangeAccent,
          title: 'Module Exercise Files',
          subtitle: 'ZIP · 14.7 MB',
          trailingIcon: Icons.download_rounded,
          locked: !_hasPurchased,
          onTap: _hasPurchased ? () {} : _showPurchaseDialog,
        ),
      ],
    );
  }

  // ── Notes Tab ─────────────────────────────────────────────────────────────

  Widget _buildNotesTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Notes',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _textPrimary),
              ),
              TextButton.icon(
                icon: const Icon(Icons.add, size: 16, color: _primary),
                label: const Text('Add at 02:45',
                    style: TextStyle(color: _primary, fontSize: 12)),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                _NoteCard(
                  timestamp: '01:20',
                  text:
                  'Remember to use the 8pt grid system for consistent spacing across all components.',
                  primaryColor: _primary,
                ),
                const SizedBox(height: 8),
                _NoteCard(
                  timestamp: '04:55',
                  text:
                  'Alignment is everything — objects should snap to a common axis.',
                  primaryColor: _primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Q&A Tab ───────────────────────────────────────────────────────────────

  Widget _buildQnaTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _cardBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.forum_outlined,
                  size: 40, color: _textSecondary),
            ),
            const SizedBox(height: 20),
            const Text(
              'No questions yet',
              style: TextStyle(
                  color: _textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Be the first to start a discussion\nabout this lesson.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_comment_outlined, size: 16),
              label: const Text('Ask a Question'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// Sub-widgets
// ===========================================================================

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.index,
    required this.isCurrent,
    required this.canPlay,
    required this.hasPurchased,
    required this.primaryColor,
    required this.freeTagColor,
    required this.lockedColor,
    required this.onTap,
  });

  final LessonVideo lesson;
  final int index;
  final bool isCurrent;
  final bool canPlay;
  final bool hasPurchased;
  final Color primaryColor;
  final Color freeTagColor;
  final Color lockedColor;
  final VoidCallback onTap;

  static const Color _surface = Color(0xFF1C1C2E);
  static const Color _cardBg = Color(0xFF252540);
  static const Color _textPrimary = Color(0xFFECEAFF);
  static const Color _textSecondary = Color(0xFF9492B8);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: canPlay ? 1.0 : 0.55,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isCurrent
                ? primaryColor.withOpacity(0.18)
                : _cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isCurrent ? primaryColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // ── Thumbnail / icon ─────────────────────────────────────
                Stack(
                  children: [
                    Container(
                      width: 72,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isCurrent
                            ? Icons.play_circle_fill
                            : canPlay
                            ? Icons.play_circle_outline
                            : Icons.lock_outline,
                        color: isCurrent
                            ? primaryColor
                            : canPlay
                            ? _textSecondary
                            : lockedColor,
                        size: 28,
                      ),
                    ),
                    // Progress bar overlay at bottom of thumbnail
                    if (lesson.watchProgress > 0)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(8)),
                          child: LinearProgressIndicator(
                            value: lesson.watchProgress,
                            minHeight: 3,
                            backgroundColor: Colors.white12,
                            color: lesson.watchProgress >= 1.0
                                ? freeTagColor
                                : primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 12),

                // ── Title + meta ─────────────────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isCurrent
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: canPlay ? _textPrimary : _textSecondary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.schedule,
                              size: 11, color: _textSecondary),
                          const SizedBox(width: 3),
                          Text(
                            lesson.duration,
                            style: const TextStyle(
                                fontSize: 11, color: _textSecondary),
                          ),
                          const SizedBox(width: 8),
                          // Tag
                          if (lesson.isFree)
                            _Tag(label: 'FREE', color: freeTagColor)
                          else if (!hasPurchased)
                            _Tag(label: 'LOCKED', color: lockedColor),
                          if (lesson.watchProgress >= 1.0)
                            const _Tag(label: '✓ Done', color: Color(0xFF00C896)),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Playing indicator ────────────────────────────────────
                if (isCurrent)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _PlayingBars(color: primaryColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          color: color,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Animated "now playing" bars indicator
class _PlayingBars extends StatefulWidget {
  const _PlayingBars({required this.color});
  final Color color;

  @override
  State<_PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<_PlayingBars>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    final delays = [0, 150, 300];
    _controllers = delays
        .map((d) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true, period: Duration(milliseconds: 600 + d)))
        .toList();
    _anims = _controllers
        .map((c) => Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)))
        .toList();
    for (final c in _controllers) {
      c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _anims[i],
          builder: (_, __) => Container(
            width: 3,
            height: 16 * _anims[i].value,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

class _ResourceTile extends StatelessWidget {
  const _ResourceTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailingIcon,
    required this.locked,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final IconData trailingIcon;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const Color cardBg = Color(0xFF252540);
    const Color textPrimary = Color(0xFFECEAFF);
    const Color textSecondary = Color(0xFF9492B8);

    return Opacity(
      opacity: locked ? 0.5 : 1.0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Icon(locked ? Icons.lock_outline : trailingIcon,
                  color: textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard(
      {required this.timestamp, required this.text, required this.primaryColor});
  final String timestamp;
  final String text;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(timestamp,
                style: TextStyle(
                    fontSize: 11,
                    color: primaryColor,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style:
                const TextStyle(color: Color(0xFFECEAFF), fontSize: 13, height: 1.4)),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.more_vert, color: Color(0xFF9492B8), size: 16),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Purchase bottom sheet
// ---------------------------------------------------------------------------

class _PurchaseSheet extends StatelessWidget {
  const _PurchaseSheet(
      {required this.primaryColor, required this.onPurchase});
  final Color primaryColor;
  final VoidCallback onPurchase;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      decoration: const BoxDecoration(
        color: Color(0xFF252540),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child:
            Icon(Icons.lock_open_outlined, color: primaryColor, size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'Unlock Full Course',
            style: TextStyle(
                color: Color(0xFFECEAFF),
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get unlimited access to all 6 lessons, resources,\nnotes, and Q&A discussions.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9492B8), fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _BenefitChip(label: '6 Lessons', icon: Icons.play_lesson),
              const SizedBox(width: 8),
              _BenefitChip(label: 'Resources', icon: Icons.folder_open),
              const SizedBox(width: 8),
              _BenefitChip(label: 'Certificate', icon: Icons.workspace_premium),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPurchase,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text(
                'Purchase Course — \$49.99',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Maybe later',
                style: TextStyle(color: Color(0xFF9492B8))),
          ),
        ],
      ),
    );
  }
}

class _BenefitChip extends StatelessWidget {
  const _BenefitChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF9492B8), size: 18),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF9492B8), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}