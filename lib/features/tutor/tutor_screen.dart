import 'package:flutter/material.dart';

class TutorScreen extends StatefulWidget {
  const TutorScreen({super.key});
  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  final controller = TextEditingController();
  String answer = 'المعلم الذكي جاهز للربط بالخادم. ستتم إضافة الإجابات المعتمدة على كتب المنهاج بعد رفع الكتب وإعداد خدمة الذكاء الاصطناعي.';
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المعلم الذكي', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('اكتب سؤالك أو أرسل صورة للتمرين. خيارات التسجيل الصوتي والاستماع إلى الشرح ستُفعّل بعد ربط خدمات الصوت.'),
    const SizedBox(height: 18),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(answer))),
    const SizedBox(height: 12),
    TextField(controller: controller, minLines: 2, maxLines: 5, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'اكتب سؤالك هنا...')),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: () => setState(() { answer = controller.text.trim().isEmpty ? 'اكتب السؤال أولاً.' : 'تم تسجيل سؤالك محلياً كنموذج أولي. لم يتم إرسال السؤال إلى خدمة ذكاء اصطناعي بعد.'; }), icon: const Icon(Icons.send), label: const Text('إرسال السؤال')),
    const SizedBox(height: 10),
    OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.mic), label: const Text('اسأل بالصوت – قريباً')),
    OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.image), label: const Text('إرفاق صورة تمرين – قريباً')),
  ]);
}
