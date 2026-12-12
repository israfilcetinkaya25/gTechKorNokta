import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/risk.dart';

/// Uyarıların cihaz çıkışları (ses, titreşim, konuşma). Hangi kanalların
/// kullanılacağına [AlertEvent.channels] karar verir; bu sınıf yalnızca
/// uygular.
abstract interface class AlertOutput {
  /// [speech], konuşma kanalı için yerelleştirilmiş metindir.
  /// [localeCode] 'tr' veya 'en'.
  Future<void> emit(
    AlertEvent event, {
    String? speech,
    String localeCode = 'tr',
  });

  Future<void> dispose();
}

/// Çıkış üretmeyen uygulama (testler ve sessiz çalışma).
class SilentAlertOutput implements AlertOutput {
  final List<AlertEvent> emitted = [];

  @override
  Future<void> emit(
    AlertEvent event, {
    String? speech,
    String localeCode = 'tr',
  }) async => emitted.add(event);

  @override
  Future<void> dispose() async {}
}

/// Android cihaz çıkışları. Her çağrı hataya karşı korunur: ses motoru veya
/// titreşim donanımı yoksa uyarı görsel olarak yine gösterilir.
class DeviceAlertOutput implements AlertOutput {
  AudioPlayer? _player;
  FlutterTts? _tts;
  bool? _hasVibrator;
  String? _ttsLocale;

  /// Son çıkış hatası (sistem sağlığı ekranı için).
  String? lastError;

  static String assetFor(RiskLevel level) => switch (level) {
    RiskLevel.critical => 'sounds/alert_critical.wav',
    RiskLevel.high => 'sounds/alert_high.wav',
    RiskLevel.medium => 'sounds/alert_medium.wav',
    RiskLevel.sensorFault ||
    RiskLevel.insufficientData => 'sounds/alert_fault.wav',
    _ => 'sounds/alert_low.wav',
  };

  @override
  Future<void> emit(
    AlertEvent event, {
    String? speech,
    String localeCode = 'tr',
  }) async {
    final ch = event.channels;
    if (ch.contains(AlertChannelType.sound)) {
      try {
        final p = _player ??= AudioPlayer();
        await p.stop();
        await p.play(AssetSource(assetFor(event.level)));
      } catch (e) {
        lastError = 'sound: $e';
      }
    }
    if (ch.contains(AlertChannelType.vibration)) {
      try {
        _hasVibrator ??= await Vibration.hasVibrator();
        if (_hasVibrator!) {
          await Vibration.vibrate(
            pattern: event.level == RiskLevel.critical
                ? const [0, 180, 80, 180, 80, 180]
                : const [0, 220],
          );
        }
      } catch (e) {
        lastError = 'vibration: $e';
      }
    }
    if (ch.contains(AlertChannelType.speech) && speech != null) {
      try {
        final tts = _tts ??= FlutterTts();
        if (_ttsLocale != localeCode) {
          await tts.setLanguage(localeCode == 'tr' ? 'tr-TR' : 'en-US');
          _ttsLocale = localeCode;
        }
        await tts.stop();
        await tts.speak(speech);
      } catch (e) {
        lastError = 'speech: $e';
      }
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _player?.dispose();
      await _tts?.stop();
    } catch (_) {}
  }
}
