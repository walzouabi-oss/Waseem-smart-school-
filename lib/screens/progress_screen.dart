import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../services/progress_service.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/floating_background.dart';

/// صفحة التقدم والتقييم: نسبة إنجاز كل صف ومادة، ونجوم الاختبارات.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.instance;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('تقدمي وتقييمي',
            style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: FloatingBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: progress,
            builder: (context, _) {
              final totalLessons =
                  curriculum.fold(0, (sum, g) => sum + g.lessonCount);
              final completed = progress.completedLessons.length;
              final ratio = totalLessons == 0 ? 0.0 : completed / totalLessons;
              var stars = 0;
              for (final grade in curriculum) {
                for (final lesson in grade.allLessons) {
                  stars += progress.bestScore(lesson.id) ?? 0;
                }
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    children: [
                      FadeSlideIn(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: const LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [Color(0xFF5B4BDB), Color(0xFF00B4DB)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00B4DB)
                                    .withValues(alpha: 0.45),
                                blurRadius: 26,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 104,
                                    height: 104,
                                    child: CircularProgressIndicator(
                                      value: ratio,
                                      strokeWidth: 10,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.25),
                                      valueColor:
                                          const AlwaysStoppedAnimation(
                                              Color(0xFFFFC93C)),
                                    ),
                                  ),
                                  Text(
                                    '${(ratio * 100).round()}٪',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'الإنجاز الكلي',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'أكملت $completed من $totalLessons درساً',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 16),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded,
                                            color: Color(0xFFFFC93C)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'نجوم الاختبارات: $stars',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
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
                      ),
                      const SizedBox(height: 20),
                      for (var i = 0; i < curriculum.length; i++) ...[
                        FadeSlideIn(
                          index: i + 1,
                          child: _GradeProgress(gradeIndex: i),
                        ),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => _confirmReset(context),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('تصفير التقدم'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.35)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفير التقدم؟'),
        content: const Text(
            'سيتم حذف الدروس المكتملة ونتائج الاختبارات من هذا الجهاز.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('نعم، صفّر'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ProgressService.instance.resetAll();
    }
  }
}

class _GradeProgress extends StatelessWidget {
  final int gradeIndex;

  const _GradeProgress({required this.gradeIndex});

  @override
  Widget build(BuildContext context) {
    final grade = curriculum[gradeIndex];
    final progress = ProgressService.instance;
    final done =
        grade.allLessons.where((l) => progress.isCompleted(l.id)).length;
    final ratio = grade.lessonCount == 0 ? 0.0 : done / grade.lessonCount;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: grade.gradient,
                  ),
                ),
                child: Icon(grade.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  grade.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '$done/${grade.lessonCount}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 9,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor:
                  AlwaysStoppedAnimation<Color>(grade.gradient.last),
            ),
          ),
          const SizedBox(height: 14),
          for (final subject in grade.subjects)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(subject.icon, color: Colors.white70, size: 19),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      subject.name,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  Text(
                    '${subject.lessons.where((l) => progress.isCompleted(l.id)).length}/${subject.lessons.length}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
