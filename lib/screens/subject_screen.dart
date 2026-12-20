import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../services/progress_service.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/floating_background.dart';
import '../widgets/page_route.dart';
import 'lesson_screen.dart';

/// شاشة المادة: قائمة الدروس.
class SubjectScreen extends StatelessWidget {
  final GradeData grade;
  final SubjectData subject;

  const SubjectScreen({super.key, required this.grade, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text('${subject.name} — ${grade.name}',
            style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: FloatingBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: ProgressService.instance,
            builder: (context, _) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                itemCount: subject.lessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final lesson = subject.lessons[index];
                  return FadeSlideIn(
                    index: index,
                    child: _LessonTile(
                      number: index + 1,
                      lesson: lesson,
                      gradient: subject.gradient,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final int number;
  final Lesson lesson;
  final List<Color> gradient;

  const _LessonTile({
    required this.number,
    required this.lesson,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.instance;
    final completed = progress.isCompleted(lesson.id);
    final score = progress.bestScore(lesson.id);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.of(context)
            .push(FadeScaleRoute(page: LessonScreen(lesson: lesson))),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: gradient,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: gradient.last.withValues(alpha: 0.55),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: completed
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 30)
                    : Text(
                        '$number',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.summary,
                      style:
                          const TextStyle(color: Colors.white70, height: 1.45),
                    ),
                    if (score != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFFC93C), size: 18),
                          const SizedBox(width: 4),
                          Text(
                            'أفضل نتيجة في الاختبار: $score من ${lesson.quiz.length}',
                            style: const TextStyle(
                                color: Color(0xFFFFC93C), fontSize: 13.5),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white54, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
