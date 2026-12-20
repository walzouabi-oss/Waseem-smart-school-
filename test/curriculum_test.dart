import 'package:flutter_test/flutter_test.dart';
import 'package:waseem_smart_school/data/curriculum.dart';

void main() {
  test('كل صف فيه مواد ودروس، ومعرّفات الدروس فريدة', () {
    final ids = <String>{};
    for (final grade in curriculum) {
      expect(grade.subjects, isNotEmpty, reason: grade.name);
      for (final subject in grade.subjects) {
        expect(subject.lessons, isNotEmpty, reason: subject.name);
        for (final lesson in subject.lessons) {
          expect(ids.add(lesson.id), isTrue,
              reason: 'معرّف مكرر: ${lesson.id}');
          expect(lesson.explanation, isNotEmpty, reason: lesson.title);
          expect(lesson.exercises, isNotEmpty, reason: lesson.title);
          expect(lesson.quiz.length, 3, reason: lesson.title);
          for (final question in lesson.quiz) {
            expect(question.correctIndex,
                inInclusiveRange(0, question.options.length - 1),
                reason: lesson.title);
          }
        }
      }
    }
  });
}
