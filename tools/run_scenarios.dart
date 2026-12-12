// Bütün hazır senaryoları başsız çalıştırır ve özet tablo yazdırır.
// Kullanım: dart run tools/run_scenarios.dart
// Beklentisi karşılanmayan senaryo varsa 1 koduyla çıkar (CI için).
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:gtech_mobile/domain/algorithms/vehicle_defaults.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_library.dart';
import 'package:gtech_mobile/infrastructure/simulation/scenario_runner.dart';

void main() {
  final profiles = {for (final p in VehicleDefaults.builtInProfiles()) p.id: p};
  final runner = ScenarioRunner();
  String f(double? v) => v == null ? '  -  ' : v.toStringAsFixed(2);
  print(
    'senaryo                 sonuc  seviyeler                      '
    'TP    FP   FN   P     R     MAE   vMAE  tHaz  tRef  idSw ms',
  );
  var failed = 0;
  for (final s in ScenarioLibrary.all()) {
    final profile =
        profiles[s.vehicleProfileId ?? VehicleDefaults.defaultProfileId]!;
    final r = runner.run(s, profile);
    if (r.passed == false) failed++;
    final levels = r.maxLevelBySide.entries
        .map((e) => '${e.key.name}:${e.value.name}')
        .join(',');
    print(
      '${s.id.padRight(23)} ${(r.passed?.toString() ?? '-').padRight(6)} '
      '${levels.padRight(30)} '
      '${r.truePositives.toString().padRight(5)} '
      '${r.falsePositives.toString().padRight(4)} '
      '${r.falseNegatives.toString().padRight(4)} '
      '${f(r.precision)} ${f(r.recall)} ${f(r.positionMae)} '
      '${f(r.velocityMae)} ${f(r.firstHazardTime)} '
      '${f(r.referenceHazardTime)} ${r.idSwitches.toString().padRight(4)} '
      '${(r.computeMicros / 1000).toStringAsFixed(0)}'
      '${r.sensorFaultSeen ? ' FAULT' : ''}'
      '${r.failureReasons.isEmpty ? '' : ' ${r.failureReasons}'}',
    );
  }
  if (failed > 0) {
    print('$failed senaryo beklentiyi karsilamadi.');
    exitCode = 1;
  }
}
