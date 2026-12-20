import 'package:flutter/material.dart';

/// سؤال في الاختبار القصير بنهاية الدرس.
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// تمرين مع حلّه (يظهر الحل عند الضغط).
class Exercise {
  final String question;
  final String solution;

  const Exercise({required this.question, required this.solution});
}

/// درس واحد كامل: شرح + مثال محلول + تمارين + اختبار قصير.
class Lesson {
  /// معرّف فريد ثابت، مثل: g9-math-1 — يُستخدم لحفظ التقدم، لا تغيّره بعد النشر.
  final String id;
  final String title;

  /// سطر واحد يلخّص الدرس ويظهر في قائمة الدروس.
  final String summary;

  /// فقرات الشرح بالترتيب.
  final List<String> explanation;

  /// عنوان المثال المحلول.
  final String exampleTitle;

  /// خطوات حل المثال، خطوة في كل عنصر.
  final List<String> exampleSteps;

  final List<Exercise> exercises;
  final List<QuizQuestion> quiz;

  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.exampleTitle,
    required this.exampleSteps,
    required this.exercises,
    required this.quiz,
  });

  /// النص الكامل الذي يقرأه الشرح الصوتي.
  String get speechText {
    final buffer = StringBuffer()
      ..writeln(title)
      ..writeln(summary);
    for (final paragraph in explanation) {
      buffer.writeln(paragraph);
    }
    buffer.writeln('مثال محلول: $exampleTitle');
    for (var i = 0; i < exampleSteps.length; i++) {
      buffer.writeln('الخطوة ${i + 1}: ${exampleSteps[i]}');
    }
    return buffer.toString();
  }
}

/// مادة دراسية داخل صف.
class SubjectData {
  final String id;
  final String name;
  final IconData icon;

  /// لونان لتدرّج بطاقة المادة.
  final List<Color> gradient;
  final List<Lesson> lessons;

  const SubjectData({
    required this.id,
    required this.name,
    required this.icon,
    required this.gradient,
    required this.lessons,
  });
}

/// صف دراسي كامل بمواده.
class GradeData {
  final String id;
  final String name;

  /// وصف قصير يظهر تحت اسم الصف.
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final List<SubjectData> subjects;

  const GradeData({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.subjects,
  });

  int get lessonCount =>
      subjects.fold(0, (sum, subject) => sum + subject.lessons.length);

  List<Lesson> get allLessons =>
      subjects.expand((subject) => subject.lessons).toList();
}
