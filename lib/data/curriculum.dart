import '../models/lesson.dart';
import 'grade11.dart';
import 'grade3.dart';
import 'grade7.dart';
import 'grade9.dart';

/// المنهاج كاملاً: كل الصفوف بموادها ودروسها.
///
/// بنية البيانات:
/// - كل صف في ملف مستقل داخل مجلد data (grade3.dart, grade7.dart, ...).
/// - لإضافة درس: افتح ملف الصف، وانسخ أي Lesson داخل المادة المطلوبة
///   ثم غيّر معرّفه (id) ومحتواه. لا حاجة لتعديل أي ملف آخر.
/// - لإضافة مادة أو صف جديد: أضف SubjectData أو GradeData بنفس الطريقة،
///   وأضف الصف الجديد إلى القائمة التالية.
const List<GradeData> curriculum = [grade3, grade7, grade9, grade11];
