import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../services/progress_service.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/floating_background.dart';
import '../widgets/page_route.dart';
import '../widgets/tilt_card.dart';
import 'subject_screen.dart';

/// شاشة الصف: عرض المواد.
class GradeScreen extends StatelessWidget {
  final GradeData grade;

  const GradeScreen({super.key, required this.grade});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(grade.name,
            style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: FloatingBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: ProgressService.instance,
            builder: (context, _) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Text(
                    grade.subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'اختر المادة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final twoColumns = constraints.maxWidth > 720;
                      final cardWidth = twoColumns
                          ? (constraints.maxWidth - 16) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          for (var i = 0; i < grade.subjects.length; i++)
                            SizedBox(
                              width: cardWidth,
                              child: FadeSlideIn(
                                index: i,
                                child: _SubjectCard(
                                  grade: grade,
                                  subject: grade.subjects[i],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final GradeData grade;
  final SubjectData subject;

  const _SubjectCard({required this.grade, required this.subject});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.instance;
    final done =
        subject.lessons.where((l) => progress.isCompleted(l.id)).length;
    return TiltCard(
      gradient: subject.gradient,
      onTap: () => Navigator.of(context).push(
        FadeScaleRoute(page: SubjectScreen(grade: grade, subject: subject)),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
            ),
            child: Icon(subject.icon, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${subject.lessons.length} دروس • أنجزت $done',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          if (done == subject.lessons.length && done > 0)
            const Icon(Icons.verified_rounded,
                color: Color(0xFFFFC93C), size: 28)
          else
            const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white70, size: 20),
        ],
      ),
    );
  }
}
