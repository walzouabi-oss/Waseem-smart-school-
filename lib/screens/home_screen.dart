import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../models/lesson.dart';
import '../services/progress_service.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/floating_background.dart';
import '../widgets/page_route.dart';
import '../widgets/tilt_card.dart';
import 'grade_screen.dart';
import 'progress_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.instance;
    return Scaffold(
      body: FloatingBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: progress,
            builder: (context, _) {
              final totalLessons =
                  curriculum.fold(0, (sum, g) => sum + g.lessonCount);
              final completed = progress.completedLessons.length;
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader(context, completed, totalLessons)),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    sliver: SliverToBoxAdapter(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final twoColumns = constraints.maxWidth > 720;
                          final cardWidth = twoColumns
                              ? (constraints.maxWidth - 16) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              for (var i = 0; i < curriculum.length; i++)
                                SizedBox(
                                  width: cardWidth,
                                  child: FadeSlideIn(
                                    index: i,
                                    child: _GradeCard(grade: curriculum[i]),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int completed, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF5B4BDB), Color(0xFF00B4DB)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00B4DB).withValues(alpha: 0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.school_rounded,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مدرسة وسيم الذكية',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      'المنهاج السوري — شرح وحلول وشرح صوتي',
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تقدمي وتقييمي',
                onPressed: () => Navigator.of(context)
                    .push(FadeScaleRoute(page: const ProgressScreen())),
                icon: const Icon(Icons.emoji_events_rounded,
                    color: Color(0xFFFFC93C), size: 32),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                const Icon(Icons.rocket_launch_rounded,
                    color: Color(0xFFFFC93C)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    completed == 0
                        ? 'أهلاً بك! اختر صفّك وابدأ أول درس.'
                        : 'أنجزت $completed من $total درساً. واصل التقدم!',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'اختر الصف',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeCard extends StatelessWidget {
  final GradeData grade;

  const _GradeCard({required this.grade});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.instance;
    final done =
        grade.allLessons.where((l) => progress.isCompleted(l.id)).length;
    final ratio = grade.lessonCount == 0 ? 0.0 : done / grade.lessonCount;
    return TiltCard(
      gradient: grade.gradient,
      onTap: () => Navigator.of(context)
          .push(FadeScaleRoute(page: GradeScreen(grade: grade))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.4)),
                ),
                child: Icon(grade.icon, color: Colors.white, size: 32),
              ),
              const Spacer(),
              const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white70, size: 20),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            grade.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            grade.subtitle,
            style: const TextStyle(color: Colors.white70, fontSize: 14.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.menu_book_rounded,
                  color: Colors.white.withValues(alpha: 0.9), size: 18),
              const SizedBox(width: 6),
              Text(
                '${grade.subjects.length} مواد • ${grade.lessonCount} درساً',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              const Spacer(),
              Text(
                '$done/${grade.lessonCount}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFFFC93C)),
            ),
          ),
        ],
      ),
    );
  }
}
