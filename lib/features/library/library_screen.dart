
import 'package:flutter/material.dart';
import 'pdf_book_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.selectedGrade,
    required this.onGradeChanged,
    required this.onBackToGrades,
  });

  final String? selectedGrade;
  final ValueChanged<String> onGradeChanged;
  final VoidCallback onBackToGrades;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String? selectedSubject;

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedGrade != widget.selectedGrade) {
      selectedSubject = null;
    }
  }

  List<String> get subjects {
    if (widget.selectedGrade == 'الصف الحادي عشر العلمي') {
      return [
        'اللغة العربية',
        'اللغة الإنكليزية',
        'اللغة الفرنسية',
        'الرياضيات',
        'الفيزياء',
        'الكيمياء',
        'علم الأحياء',
        'التربية الوطنية',
        'التربية الدينية',
      ];
    }

    if (widget.selectedGrade == 'الصف التاسع') {
      return [
        'اللغة العربية',
        'اللغة الإنكليزية',
        'اللغة الفرنسية',
        'الرياضيات',
        'العلوم',
        'الاجتماعيات',
        'التربية الوطنية',
        'التربية الدينية',
      ];
    }

    return [
      'اللغة العربية',
      'اللغة الإنكليزية',
      'الرياضيات',
      'العلوم',
      'الاجتماعيات',
      'التربية الدينية',
    ];
  }

  void _openBook(String title, String assetPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfBookScreen(
          title: title,
          assetPath: assetPath,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grade = widget.selectedGrade;

    if (grade == null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'المكتبة المدرسية',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('اختر الصف الدراسي لعرض المواد.'),
          const SizedBox(height: 16),
          for (final item in [
            'الصف الثالث',
            'الصف السادس',
            'الصف التاسع',
            'الصف الحادي عشر العلمي',
          ])
            Card(
              child: ListTile(
                leading: const Icon(Icons.folder_copy_outlined),
                title: Text(item),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => widget.onGradeChanged(item),
              ),
            ),
        ],
      );
    }

    if (selectedSubject != null) {
      final isGradeNineMath =
          grade == 'الصف التاسع' && selectedSubject == 'الرياضيات';

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextButton.icon(
            onPressed: () => setState(() => selectedSubject = null),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('العودة إلى المواد'),
          ),
          const SizedBox(height: 12),
          Text(
            selectedSubject!,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          Text(grade, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),

          if (isGradeNineMath) ...[if (isGradeNineMath) ...[
  const Text(
    'الكتب الدراسية المتاحة',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 12),
  Card(
    child: ListTile(
      leading: const Icon(Icons.menu_book, color: Colors.blue),
      title: const Text('كتاب الجبر'),
      subtitle: const Text('الصف التاسع'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => _openBook(
        'كتاب الجبر - الصف التاسع',
        'assets/books/grade9/algebra/9-Algebra.pdf',
      ),
    ),
  ),
  Card(
    child: ListTile(
      leading: const Icon(Icons.menu_book, color: Colors.blue),
      title: const Text('كتاب الهندسة'),
      subtitle: const Text('الصف التاسع'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => _openBook(
        'كتاب الهندسة - الصف التاسع',
        'assets/books/grade9/geometry/9-Geometry.pdf',
      ),
    ),
  ),
] else if (grade == 'الصف التاسع' &&
    selectedSubject == 'اللغة الفرنسية') ...[
  const Text(
    'الكتب الدراسية المتاحة',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 12),
  Card(
    child: ListTile(
      leading: const Icon(Icons.menu_book, color: Colors.blue),
      title: const Text('Imar – Livre de l’élève'),
      subtitle: const Text('Français - 9ème année - 2025/2026'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => _openBook(
        'Imar – Livre de l’élève',
        'assets/books/grade9/french/9-French-SB-compressed.pdf',
      ),
    ),
  ),
] else ...[
  const Card(
    child: ListTile(
      leading: Icon(Icons.menu_book),
      title: Text('الكتب الدراسية'),
      subtitle: Text('سيتم إضافة كتب هذه المادة لاحقاً.'),
    ),
  ),
  const Card(
    child: ListTile(
      leading: Icon(Icons.description_outlined),
      title: Text('الدروس والصفحات'),
      subtitle: Text('ستظهر الدروس بعد إضافة الكتاب المعتمد.'),
    ),
  ),
],
            const Text(
              'الكتب الدراسية المتاحة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book, color: Colors.blue),
                title: const Text('كتاب الجبر'),
                subtitle: const Text('الصف التاسع'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _openBook(
                  'كتاب الجبر - الصف التاسع',
                  'assets/books/grade9/algebra/9-Algebra.pdf',
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book, color: Colors.blue),
                title: const Text('كتاب الهندسة'),
                subtitle: const Text('الصف التاسع'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _openBook(
                  'كتاب الهندسة - الصف التاسع',
                  'assets/books/grade9/geometry/9-Geometry.pdf',
                ),
              ),
            ),
          ] else ...[
            const Card(
              child: ListTile(
                leading: Icon(Icons.menu_book),
                title: Text('الكتب الدراسية'),
                subtitle: Text('سيتم إضافة كتب هذه المادة لاحقاً.'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.description_outlined),
                title: Text('الدروس والصفحات'),
                subtitle: Text('ستظهر الدروس بعد إضافة الكتاب المعتمد.'),
              ),
            ),
          ],
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextButton.icon(
          onPressed: widget.onBackToGrades,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('العودة إلى الصفوف'),
        ),
        const SizedBox(height: 8),
        Text(
          grade,
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('اختر المادة التي تريد دراستها:'),
        const SizedBox(height: 16),
        for (final subject in subjects)
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(subject),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => setState(() => selectedSubject = subject),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'قائمة المواد أولية، وسيتم تدقيقها ومطابقتها مع الكتب السورية المعتمدة عند إضافتها.',
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }
}
