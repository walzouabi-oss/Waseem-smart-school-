import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class TutorScreen extends StatefulWidget {
  const TutorScreen({super.key});

  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  final controller = TextEditingController();
  String answer = 'أهلاً بك! اكتب سؤالك هنا. هذه شاشة تجريبية، وسيتم ربطها بخدمة المعلم الذكي بعد تجهيز الخادم والكتب.';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _sendQuestion() {
    final question = controller.text.trim();
    setState(() {
      answer = question.isEmpty
          ? 'اكتب سؤالك أولاً ثم اضغط إرسال.'
          : 'استلمت سؤالك: «$question»\n\nهذه نسخة واجهة تجريبية؛ لم يتم إرسال السؤال إلى نموذج ذكاء اصطناعي بعد. سنفعّل الإجابات التعليمية بعد ربط الخادم ومصادر المنهاج.';
    });
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('المعلم الذكي', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('اسأل عن درس أو مسألة. ستظهر الإجابة هنا بعد تفعيل خدمة الذكاء الاصطناعي.'),
          const SizedBox(height: 16),
          Card(
            color: AppTheme.navy,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome, color: AppTheme.gold),
                  const SizedBox(width: 10),
                  Expanded(child: Text(answer, style: const TextStyle(color: Colors.white, height: 1.5))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            minLines: 3,
            maxLines: 6,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'مثلاً: اشرح لي طريقة حل المعادلة...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _sendQuestion,
            icon: const Icon(Icons.send_rounded),
            label: const Text('إرسال السؤال التجريبي'),
          ),
          const SizedBox(height: 10),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline, color: AppTheme.navy),
              title: Text('حالة الخدمة'),
              subtitle: Text('المحادثة تعمل كواجهة محلية فقط حالياً. لا توجد إجابات مولدة بالذكاء الاصطناعي قبل إعداد الخادم ومزود النموذج.'),
            ),
          ),
        ],
      );
}
