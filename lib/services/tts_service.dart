import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// الشرح الصوتي: قراءة نص الدرس بالعربية عبر محرك تحويل النص إلى كلام
/// الموجود في الجهاز (Android / iOS / المتصفح).
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  /// true أثناء القراءة — تستخدمه الواجهة لتبديل زر الاستماع/الإيقاف.
  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);

  Future<void> _init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      // العربية الفصحى العامة؛ إن لم تتوفر على الجهاز جرّب لهجات عربية أخرى.
      final available = await _tts.isLanguageAvailable('ar-SA');
      if (available == true) {
        await _tts.setLanguage('ar-SA');
      } else {
        await _tts.setLanguage('ar');
      }
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {
      // إن غاب محرك الصوت على الجهاز نتابع بصمت؛ الواجهة تعرض تنبيهاً.
    }
    _tts.setCompletionHandler(() => isSpeaking.value = false);
    _tts.setCancelHandler(() => isSpeaking.value = false);
    _tts.setErrorHandler((_) => isSpeaking.value = false);
  }

  /// يقرأ النص. يعيد false إن تعذّرت القراءة (لا يوجد صوت عربي مثلاً).
  Future<bool> speak(String text) async {
    await _init();
    try {
      await _tts.stop();
      isSpeaking.value = true;
      final result = await _tts.speak(text);
      // flutter_tts يعيد 1 عند بدء القراءة بنجاح على أندرويد و iOS.
      if (result == 0) {
        isSpeaking.value = false;
        return false;
      }
      return true;
    } catch (_) {
      isSpeaking.value = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    isSpeaking.value = false;
  }
}
