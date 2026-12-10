import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String voice = 'صوت المدرس الأول';
  final voices = const ['صوت المدرس الأول', 'صوت المدرس الثاني', 'صوت المدرس الثالث'];
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('الإعدادات', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 16),
    const Text('اختيار صوت المدرس', style: TextStyle(fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    DropdownButtonFormField<String>(value: voice, decoration: const InputDecoration(border: OutlineInputBorder()), items: [for (final v in voices) DropdownMenuItem(value: v, child: Text(v))], onChanged: (v) { if (v != null) setState(() => voice = v); }),
    const SizedBox(height: 8),
    const Text('هذه أسماء تجريبية للاختيار في الواجهة؛ الأصوات الفعلية ستظهر بعد ربط محرك النطق العربي واختبار جودته.'),
    const Divider(height: 32),
    const ListTile(leading: Icon(Icons.devices), title: Text('الأجهزة المدعومة'), subtitle: Text('Android وWindows وmacOS وLinux عند بناء النسخة الخاصة بكل نظام.')),
  ]);
}
