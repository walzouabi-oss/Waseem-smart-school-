import 'package:flutter/material.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المكتبة المدرسية', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('اختر الصف ثم المادة والكتاب والصفحة. ستتم إضافة فهرسة الكتب وشرح الصفحات بعد استيراد نسخ الكتب الرسمية.'),
    const SizedBox(height: 16),
    for (final grade in ['الثالث', 'السادس', 'التاسع', 'الحادي عشر العلمي'])
      Card(child: ListTile(leading: const Icon(Icons.folder_copy_outlined), title: Text('الصف $grade'), trailing: const Icon(Icons.chevron_left))),
    const SizedBox(height: 12),
    const Text('تنبيه: لا توجد كتب مرفقة حالياً؛ لذلك لا يعرض التطبيق عناوين دروس أو أرقام صفحات غير موثقة.'),
  ]);
}
