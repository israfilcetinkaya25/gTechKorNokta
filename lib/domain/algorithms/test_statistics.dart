import '../models/app_models.dart';
import '../models/enums.dart';
import '../models/risk.dart';

/// Saklanan test sonuçlarının özeti.
///
/// Bütün değerler senaryo koşucusunun, simülasyonun referans (gerçek durum)
/// verisine karşı ölçtüğü sayılardan türetilir. Ölçülemeyen değer null
/// kalır; hiçbir değer tahmin edilmez veya varsayılanla doldurulmaz.
class TestSummary {
  const TestSummary({
    required this.totalRuns,
    required this.latest,
    required this.passed,
    required this.failed,
    required this.noExpectation,
    required this.truePositives,
    required this.falsePositives,
    required this.falseNegatives,
    required this.meanPositionMae,
    required this.meanVelocityMae,
    required this.meanAlertDelay,
    required this.meanFalseAlarmRate,
  });

  static const TestSummary empty = TestSummary(
    totalRuns: 0,
    latest: [],
    passed: 0,
    failed: 0,
    noExpectation: 0,
    truePositives: 0,
    falsePositives: 0,
    falseNegatives: 0,
    meanPositionMae: null,
    meanVelocityMae: null,
    meanAlertDelay: null,
    meanFalseAlarmRate: null,
  );

  /// Saklanan bütün koşuların sayısı (yinelenen koşular dahil).
  final int totalRuns;

  /// Her senaryo + profil çifti için en yeni sonuç (en yeni başta).
  /// Aşağıdaki bütün sayılar yalnızca bu listeden hesaplanır; aynı
  /// senaryonun yeniden koşulması toplamları şişirmez.
  final List<TestResult> latest;

  final int passed;
  final int failed;

  /// Beklenti tanımlı olmayan (geçti/kaldı denemeyen) sonuç sayısı.
  final int noExpectation;

  final int truePositives;
  final int falsePositives;
  final int falseNegatives;

  /// Senaryo başına ortalama konum hatalarının ortalaması (m).
  final double? meanPositionMae;

  /// Senaryo başına ortalama hız hatalarının ortalaması (m/s).
  final double? meanVelocityMae;

  /// Uyarı gecikmelerinin ortalaması (s); negatif değer erken uyarıdır.
  final double? meanAlertDelay;

  /// Yanlış alarm oranlarının ortalaması (0–1).
  final double? meanFalseAlarmRate;

  /// Toplam sayımlardan kesinlik; payda sıfırsa null.
  double? get precision {
    final d = truePositives + falsePositives;
    return d == 0 ? null : truePositives / d;
  }

  /// Toplam sayımlardan duyarlılık; payda sıfırsa null.
  double? get recall {
    final d = truePositives + falseNegatives;
    return d == 0 ? null : truePositives / d;
  }
}

/// Uyarı geçmişinin seviye ve veri türüne göre sayımı. Gerçek ve sentetik
/// uyarılar hiçbir zaman aynı sayıda toplanmaz.
class AlertCounts {
  const AlertCounts({required this.real, required this.synthetic});

  final Map<RiskLevel, int> real;
  final Map<RiskLevel, int> synthetic;

  int get realTotal => real.values.fold(0, (a, b) => a + b);
  int get syntheticTotal => synthetic.values.fold(0, (a, b) => a + b);

  /// Geçmişte görülen seviyeler, öncelik sırasıyla (en yüksek başta).
  List<RiskLevel> get levels {
    final all = {...real.keys, ...synthetic.keys}.toList()
      ..sort((a, b) {
        final p = b.priority.compareTo(a.priority);
        return p != 0 ? p : a.index.compareTo(b.index);
      });
    return all;
  }
}

/// Kayıtlı oturumların veri türüne göre sayımı.
class SessionCounts {
  const SessionCounts({
    required this.real,
    required this.synthetic,
    required this.realDuration,
    required this.syntheticDuration,
  });

  final int real;
  final int synthetic;

  /// Toplam süre (s).
  final double realDuration;
  final double syntheticDuration;
}

abstract final class TestStatistics {
  static double? _mean(Iterable<double?> values) {
    var sum = 0.0;
    var n = 0;
    for (final v in values) {
      if (v == null || !v.isFinite) continue;
      sum += v;
      n++;
    }
    return n == 0 ? null : sum / n;
  }

  /// Her senaryo + profil çifti için en yeni sonucu seçer (en yeni başta).
  static List<TestResult> latestPerCase(Iterable<TestResult> results) {
    final byCase = <String, TestResult>{};
    for (final r in results) {
      final key = '${r.scenarioId}\u0000${r.profileId}';
      final prev = byCase[key];
      if (prev == null || r.time.isAfter(prev.time)) byCase[key] = r;
    }
    return byCase.values.toList()..sort((a, b) => b.time.compareTo(a.time));
  }

  static TestSummary summarize(List<TestResult> results) {
    if (results.isEmpty) return TestSummary.empty;
    final latest = latestPerCase(results);
    int sum(String key) =>
        latest.fold(0, (a, r) => a + ((r.metrics[key] as num?)?.toInt() ?? 0));
    return TestSummary(
      totalRuns: results.length,
      latest: latest,
      passed: latest.where((r) => r.passed == true).length,
      failed: latest.where((r) => r.passed == false).length,
      noExpectation: latest.where((r) => r.passed == null).length,
      truePositives: sum('truePositives'),
      falsePositives: sum('falsePositives'),
      falseNegatives: sum('falseNegatives'),
      meanPositionMae: _mean(latest.map((r) => r.metric('positionMae'))),
      meanVelocityMae: _mean(latest.map((r) => r.metric('velocityMae'))),
      meanAlertDelay: _mean(latest.map((r) => r.metric('alertDelay'))),
      meanFalseAlarmRate: _mean(latest.map((r) => r.metric('falseAlarmRate'))),
    );
  }

  static AlertCounts countAlerts(Iterable<AlertEvent> alerts) {
    final real = <RiskLevel, int>{};
    final synthetic = <RiskLevel, int>{};
    for (final a in alerts) {
      final m = a.synthetic ? synthetic : real;
      m[a.level] = (m[a.level] ?? 0) + 1;
    }
    return AlertCounts(real: real, synthetic: synthetic);
  }

  static SessionCounts countSessions(Iterable<SimulationSession> sessions) {
    var real = 0;
    var synthetic = 0;
    var realDuration = 0.0;
    var syntheticDuration = 0.0;
    for (final s in sessions) {
      if (s.synthetic) {
        synthetic++;
        syntheticDuration += s.duration;
      } else {
        real++;
        realDuration += s.duration;
      }
    }
    return SessionCounts(
      real: real,
      synthetic: synthetic,
      realDuration: realDuration,
      syntheticDuration: syntheticDuration,
    );
  }
}
