import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FlutterTts tts = FlutterTts();
  List<Map<String, String>> arabicVoices = [];
  String selectedVoice = 'device-default';
  String status = 'جارٍ البحث عن الأصوات العربية على الجهاز...';
  bool isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _loadArabicVoices();
    tts.setStartHandler(() {
      if (mounted) setState(() => isSpeaking = true);
    });
    tts.setCompletionHandler(() {
      if (mounted) setState(() => isSpeaking = false);
    });
    tts.setErrorHandler((message) {
      if (mounted) {
        setState(() {
          isSpeaking = false;
          status = 'تعذر تشغيل الصوت: $message';
        });
      }
    });
  }

  Future<void> _loadArabicVoices() async {
    try {
      final dynamic result = await tts.getVoices;
      final parsed = <Map<String, String>>[];
      if (result is List) {
        for (final item in result) {
          if (item is Map) {
            final name = item['name']?.toString() ?? '';
            final locale = item['locale']?.toString() ?? '';
            if (name.isNotEmpty && locale.toLowerCase().startsWith('ar')) {
              parsed.add({'name': name, 'locale': locale});
            }
          }
        }
      }
      if (!mounted) return;
      setState(() {
        arabicVoices = parsed;
        status = parsed.isEmpty
            ? 'لم نعثر على صوت عربي مثبت. يمكنك تجربة الصوت الافتراضي أو تثبيت بيانات اللغة العربية في إعدادات تحويل النص إلى كلام في الهاتف.'
            : 'تم العثور على ${parsed.length} صوت عربي على جهازك.';
        if (selectedVoice != 'device-default' &&
            !parsed.any((voice) => _voiceKey(voice) == selectedVoice)) {
          selectedVoice = 'device-default';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => status = 'تعذر قراءة قائمة الأصوات. تحقق من محرك تحويل النص إلى كلام في إعدادات الهاتف.');
    }
  }

  String _voiceKey(Map<String, String> voice) => '${voice['name']}|${voice['locale']}';

  Future<void> _previewVoice() async {
    try {
      await tts.stop();
      await tts.setLanguage('ar-SA');
      if (selectedVoice != 'device-default') {
        final voice = arabicVoices.firstWhere((item) => _voiceKey(item) == selectedVoice);
        await tts.setVoice({'name': voice['name']!, 'locale': voice['locale']!});
      }
      await tts.setSpeechRate(0.45);
      await tts.setPitch(1.0);
      await tts.speak('مرحباً بك في مدرسة وسيم الذكية. نتعلم ونفهم ونتفوق.');
    } catch (error) {
      if (!mounted) return;
      setState(() => status = 'لم يعمل الصوت. افتح إعدادات تحويل النص إلى كلام في Samsung وثبّت صوتاً عربياً ثم أعد المحاولة.');
    }
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('الإعدادات', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          const Text('اختيار صوت المدرس', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedVoice,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'الصوت العربي',
              prefixIcon: Icon(Icons.record_voice_over),
            ),
            items: [
              const DropdownMenuItem(value: 'device-default', child: Text('الصوت الافتراضي للجهاز')),
              for (final voice in arabicVoices)
                DropdownMenuItem(
                  value: _voiceKey(voice),
                  child: Text('${voice['name']} (${voice['locale']})', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => selectedVoice = value);
            },
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: isSpeaking ? () => tts.stop() : _previewVoice,
            icon: Icon(isSpeaking ? Icons.stop_circle_outlined : Icons.play_arrow_rounded),
            label: Text(isSpeaking ? 'إيقاف المعاينة' : 'تشغيل معاينة الصوت'),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(status, style: const TextStyle(height: 1.5)),
            ),
          ),
          TextButton.icon(
            onPressed: _loadArabicVoices,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة البحث عن الأصوات'),
          ),
          const Divider(height: 30),
          const Text('إذا لم يعمل الصوت على Samsung', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'افتح إعدادات الهاتف ← الإدارة العامة ← تحويل النص إلى كلام. اختر محرك Samsung أو Google، ثم نزّل بيانات اللغة العربية إن كانت متاحة. ارجع إلى التطبيق واضغط إعادة البحث.',
            style: TextStyle(height: 1.5),
          ),
          const Divider(height: 30),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.devices, color: AppTheme.navy),
            title: Text('الأجهزة المدعومة'),
            subtitle: Text('Android وWindows وmacOS وLinux عند بناء النسخة الخاصة بكل نظام.'),
          ),
          const Text(
            'ملاحظة: المعاينة تستخدم أصوات تحويل النص إلى كلام المثبتة على الجهاز، وليست صوتاً سحابياً خاصاً بالمدرس حتى الآن.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      );
}
