import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../widgets/floating_background.dart';

/// شاشة الدرس: شرح + شرح صوتي + مثال محلول + تمارين بحلول + اختبار قصير.
class LessonScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final Set<int> _shownSolutions = <int>{};
  final Map<int, int> _answers = <int, int>{};
  bool _quizChecked = false;

  Lesson get lesson => widget.lesson;

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _toggleSpeech() async {
    final tts = TtsService.instance;
    if (tts.isSpeaking.value) {
      await tts.stop();
      return;
    }
    final ok = await tts.speak(lesson.speechText);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تعذّر تشغيل الصوت. تأكد من تثبيت صوت عربي في إعدادات الجهاز (تحويل النص إلى كلام).',
          ),
        ),
      );
    }
  }

  void _checkQuiz() {
    var correct = 0;
    for (var i = 0; i < lesson.quiz.length; i++) {
      if (_answers[i] == lesson.quiz[i].correctIndex) correct++;
    }
    setState(() => _quizChecked = true);
    ProgressService.instance.saveQuizScore(lesson.id, correct);
    if (correct == lesson.quiz.length) {
      ProgressService.instance.markCompleted(lesson.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('درس', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: FloatingBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lesson.summary,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 18),
                  _buildListenButton(),
                  const SizedBox(height: 22),
                  _SectionCard(
                    icon: Icons.lightbulb_rounded,
                    title: 'الشرح',
                    color: const Color(0xFFFFC93C),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final paragraph in lesson.explanation) ...[
                          Text(
                            paragraph,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              height: 1.9,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    icon: Icons.calculate_rounded,
                    title: 'مثال محلول: ${lesson.exampleTitle}',
                    color: const Color(0xFF4DD0E1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < lesson.exampleSteps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: const Color(0xFF00B4DB),
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    lesson.exampleSteps[i],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.5,
                                      height: 1.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    icon: Icons.edit_note_rounded,
                    title: 'تمارين مع الحلول',
                    color: const Color(0xFF00C9A7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'حاول بنفسك أولاً، ثم اضغط «إظهار الحل» للتأكد.',
                          style: TextStyle(color: Colors.white70, height: 1.6),
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < lesson.exercises.length; i++)
                          _buildExercise(i),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    icon: Icons.quiz_rounded,
                    title: 'اختبار قصير (${lesson.quiz.length} أسئلة)',
                    color: const Color(0xFFFF6B9D),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < lesson.quiz.length; i++)
                          _buildQuizQuestion(i),
                        const SizedBox(height: 8),
                        if (!_quizChecked)
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _answers.length == lesson.quiz.length
                                  ? _checkQuiz
                                  : null,
                              icon: const Icon(Icons.fact_check_rounded),
                              label: const Text('صحّح إجاباتي'),
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                textStyle: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                            ),
                          )
                        else
                          _buildQuizResult(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildCompleteButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListenButton() {
    return ValueListenableBuilder<bool>(
      valueListenable: TtsService.instance.isSpeaking,
      builder: (context, speaking, _) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF8E2DE2), Color(0xFF5B4BDB)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8E2DE2).withValues(alpha: 0.55),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _toggleSpeech,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      speaking
                          ? Icons.stop_circle_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      speaking ? 'إيقاف الشرح الصوتي' : 'استمع للشرح',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (speaking) ...[
                      const SizedBox(width: 12),
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExercise(int index) {
    final exercise = lesson.exercises[index];
    final shown = _shownSolutions.contains(index);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تمرين ${index + 1}: ${exercise.question}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () => setState(() {
              if (shown) {
                _shownSolutions.remove(index);
              } else {
                _shownSolutions.add(index);
              }
            }),
            icon: Icon(shown
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded),
            label: Text(shown ? 'إخفاء الحل' : 'إظهار الحل'),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF00C9A7).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF00C9A7).withValues(alpha: 0.45)),
              ),
              child: Text(
                exercise.solution,
                style: const TextStyle(
                    color: Colors.white, fontSize: 16, height: 1.8),
              ),
            ),
            crossFadeState:
                shown ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizQuestion(int index) {
    final question = lesson.quiz[index];
    final selected = _answers[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${index + 1}. ${question.question}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < question.options.length; i++)
            _buildOption(index, i, selected),
          if (_quizChecked) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (selected == question.correctIndex
                        ? const Color(0xFF00C9A7)
                        : const Color(0xFFFF6B6B))
                    .withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                selected == question.correctIndex
                    ? 'أحسنت! ${question.explanation}'
                    : 'الإجابة الصحيحة: ${question.options[question.correctIndex]}. ${question.explanation}',
                style: const TextStyle(color: Colors.white, height: 1.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(int questionIndex, int optionIndex, int? selected) {
    final question = lesson.quiz[questionIndex];
    final isSelected = selected == optionIndex;
    Color border = Colors.white.withValues(alpha: 0.22);
    Color background = Colors.white.withValues(alpha: 0.06);
    if (_quizChecked && optionIndex == question.correctIndex) {
      border = const Color(0xFF00C9A7);
      background = const Color(0xFF00C9A7).withValues(alpha: 0.22);
    } else if (_quizChecked && isSelected) {
      border = const Color(0xFFFF6B6B);
      background = const Color(0xFFFF6B6B).withValues(alpha: 0.22);
    } else if (isSelected) {
      border = const Color(0xFFFFC93C);
      background = const Color(0xFFFFC93C).withValues(alpha: 0.18);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _quizChecked
              ? null
              : () => setState(() => _answers[questionIndex] = optionIndex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.6),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected ? const Color(0xFFFFC93C) : Colors.white54,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    question.options[optionIndex],
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.5),
                  ),
                ),
                if (_quizChecked && optionIndex == question.correctIndex)
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF00C9A7)),
                if (_quizChecked &&
                    isSelected &&
                    optionIndex != question.correctIndex)
                  const Icon(Icons.cancel_rounded, color: Color(0xFFFF6B6B)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizResult() {
    var correct = 0;
    for (var i = 0; i < lesson.quiz.length; i++) {
      if (_answers[i] == lesson.quiz[i].correctIndex) correct++;
    }
    final perfect = correct == lesson.quiz.length;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              perfect ? Icons.emoji_events_rounded : Icons.thumb_up_rounded,
              color: const Color(0xFFFFC93C),
              size: 30,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                perfect
                    ? 'ممتاز! نتيجتك $correct من ${lesson.quiz.length}'
                    : 'نتيجتك $correct من ${lesson.quiz.length} — راجع الشرح وحاول مجدداً',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _answers.clear();
            _quizChecked = false;
          }),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('إعادة الاختبار'),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
        ),
      ],
    );
  }

  Widget _buildCompleteButton() {
    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) {
        final completed = ProgressService.instance.isCompleted(lesson.id);
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: completed
                ? null
                : () async {
                    await ProgressService.instance.markCompleted(lesson.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('أحسنت! تم تسجيل الدرس كمكتمل.')),
                      );
                    }
                  },
            icon: Icon(completed
                ? Icons.verified_rounded
                : Icons.check_circle_outline_rounded),
            label: Text(completed ? 'الدرس مكتمل' : 'أنهيت هذا الدرس'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00C9A7),
              disabledBackgroundColor:
                  const Color(0xFF00C9A7).withValues(alpha: 0.45),
              disabledForegroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.55)),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
