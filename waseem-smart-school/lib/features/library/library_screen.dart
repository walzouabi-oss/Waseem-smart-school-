import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.initialGrade});
  final String initialGrade;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late String selectedGrade;

  static const grades = ['الثالث', 'السادس', 'التاسع', 'الحادي عشر العلمي'];

  static const subjectsByGrade = <String, List<String>>{
    'الثالث': ['اللغة العربية', 'الرياضيات', 'العلوم', 'اللغة الإنكليزية', 'الدراسات الاجتماعية', 'التربية الدينية'],
    'السادس': ['اللغة العربية', 'الرياضيات', 'العلوم', 'اللغة الإنكليزية', 'الدراسات الاجتماعية', 'التربية الدينية'],
    'التاسع': ['اللغة العربية', 'اللغة الإنكليزية', 'اللغة الفرنسية', 'الرياضيات', 'الفيزياء', 'الكيمياء', 'علم الأحياء', 'التاريخ', 'الجغرافيا', 'التربية الوطنية', 'التربية الدينية'],
    'الحادي عشر العلمي': ['اللغة العربية', 'اللغة الإنكليزية', 'اللغة الفرنسية', 'الرياضيات', 'الفيزياء', 'الكيمياء', 'علم الأحياء', 'التربية الوطنية'],
  };

  @override
  void initState() {
    super.initState();
    selectedGrade = grades.contains(widget.initialGrade) ? widget.initialGrade : 'التاسع';
  }

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialGrade != widget.initialGrade && grades.contains(widget.initialGrade)) {
      selectedGrade = widget.initialGrade;
    }
  }

  void _showBookNotice(String subject) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(subject),
        content: const Text(
          'تم فتح المادة في المكتبة. لم تتم إضافة ملف الكتاب لهذه المادة بعد. عند تزويدنا بملف PDF المعتمد سنضيف فهرس الوحدات والصفحات والشرح المرتبط بالكتاب.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjects = subjectsByGrade[selectedGrade] ?? const <String>[];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('المكتبة المدرسية', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('اختر صفك لعرض قائمة المواد. اضغط على المادة لفتح بطاقة الكتاب.'),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: selectedGrade,
          decoration: const InputDecoration(labelText: 'الصف الدراسي', border: OutlineInputBorder(), prefixIcon: Icon(Icons.school_outlined)),
          items: [for (final grade in grades) DropdownMenuItem(value: grade, child: Text('الصف $grade'))],
          onChanged: (value) {
            if (value != null) setState(() => selectedGrade = value);
          },
        ),
        const SizedBox(height: 18),
        Text('مواد الصف $selectedGrade', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        for (final subject in subjects)
          Card(
            child: ListTile(
              onTap: () => _showBookNotice(subject),
              leading: const CircleAvatar(backgroundColor: Color(0xFFE9EEF5), child: Icon(Icons.menu_book_rounded, color: AppTheme.navy)),
              title: Text(subject, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('الكتاب قيد الإضافة'),
              trailing: const Icon(Icons.chevron_left),
            ),
          ),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'تنبيه: هذه قائمة مواد أولية للتنقل داخل النموذج. يجب مطابقة أسماء المواد والكتب مع طبعة المنهاج السوري التي سترسلها قبل اعتماد الفهرس النهائي.',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}
