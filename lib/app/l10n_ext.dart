import 'package:flutter/widgets.dart';

import '../domain/models/enums.dart';
import '../domain/models/risk.dart';
import '../l10n/generated/app_localizations.dart';

export '../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Etki alanı sayım türlerinin yerelleştirilmiş adları.
extension L10nLabels on AppLocalizations {
  String vehicleType(VehicleType t) => switch (t) {
    VehicleType.car => vehicleTypeCar,
    VehicleType.motorcycle => vehicleTypeMotorcycle,
    VehicleType.minibus => vehicleTypeMinibus,
    VehicleType.panelVan => vehicleTypePanelVan,
    VehicleType.pickup => vehicleTypePickup,
    VehicleType.truck => vehicleTypeTruck,
    VehicleType.bus => vehicleTypeBus,
    VehicleType.tractor => vehicleTypeTractor,
    VehicleType.tractorTrailer => vehicleTypeTractorTrailer,
    VehicleType.constructionMachine => vehicleTypeConstructionMachine,
    VehicleType.custom => vehicleTypeCustom,
  };

  String sensorType(SensorType t) => switch (t) {
    SensorType.camera => sensorTypeCamera,
    SensorType.radar => sensorTypeRadar,
    SensorType.lidar => sensorTypeLidar,
    SensorType.ultrasonic => sensorTypeUltrasonic,
    SensorType.tof => sensorTypeTof,
    SensorType.imu => sensorTypeImu,
    SensorType.gps => sensorTypeGps,
    SensorType.magnetometer => sensorTypeMagnetometer,
    SensorType.wheelSpeed => sensorTypeWheelSpeed,
    SensorType.steeringAngle => sensorTypeSteeringAngle,
    SensorType.articulationAngle => sensorTypeArticulationAngle,
    SensorType.ambientLight => sensorTypeAmbientLight,
    SensorType.rain => sensorTypeRain,
    SensorType.temperature => sensorTypeTemperature,
    SensorType.humidity => sensorTypeHumidity,
    SensorType.vibration => sensorTypeVibration,
    SensorType.power => sensorTypePower,
  };

  String objectClass(ObjectClass c) => switch (c) {
    ObjectClass.unknown => objectClassUnknown,
    ObjectClass.pedestrian => objectClassPedestrian,
    ObjectClass.bicycle => objectClassBicycle,
    ObjectClass.motorcycle => objectClassMotorcycle,
    ObjectClass.car => objectClassCar,
    ObjectClass.truck => objectClassTruck,
    ObjectClass.bus => objectClassBus,
    ObjectClass.animal => objectClassAnimal,
    ObjectClass.staticObstacle => objectClassStaticObstacle,
    ObjectClass.barrier => objectClassBarrier,
    ObjectClass.wall => objectClassWall,
    ObjectClass.trafficCone => objectClassTrafficCone,
  };

  String riskLevel(RiskLevel l) => switch (l) {
    RiskLevel.none => riskNone,
    RiskLevel.low => riskLow,
    RiskLevel.medium => riskMedium,
    RiskLevel.high => riskHigh,
    RiskLevel.critical => riskCritical,
    RiskLevel.insufficientData => riskInsufficientData,
    RiskLevel.sensorFault => riskSensorFault,
  };

  String side(ZoneSide s) => switch (s) {
    ZoneSide.left => sideLeft,
    ZoneSide.right => sideRight,
    ZoneSide.front => sideFront,
    ZoneSide.rear => sideRear,
  };

  String mode(OperatingMode m) => switch (m) {
    OperatingMode.fullSimulation => modeFullSimulation,
    OperatingMode.phoneSensors => modePhoneSensors,
    OperatingMode.hybrid => modeHybrid,
    OperatingMode.replay => modeReplay,
  };

  String modeDescription(OperatingMode m) => switch (m) {
    OperatingMode.fullSimulation => modeFullSimulationDesc,
    OperatingMode.phoneSensors => modePhoneSensorsDesc,
    OperatingMode.hybrid => modeHybridDesc,
    OperatingMode.replay => modeReplayDesc,
  };

  String dataSource(DataSource s) => switch (s) {
    DataSource.phone => sourcePhone,
    DataSource.simulated => sourceSimulated,
    DataSource.replay => sourceReplay,
    DataSource.external => sourceExternal,
  };

  String maneuver(ManeuverState m) => switch (m) {
    ManeuverState.stationary => maneuverStationary,
    ManeuverState.straight => maneuverStraight,
    ManeuverState.turningLeft => maneuverTurningLeft,
    ManeuverState.turningRight => maneuverTurningRight,
    ManeuverState.laneChangeLeft => maneuverLaneChangeLeft,
    ManeuverState.laneChangeRight => maneuverLaneChangeRight,
    ManeuverState.reversing => maneuverReversing,
  };

  String connection(SensorConnectionState s, FrameStatus f) {
    if (s == SensorConnectionState.active) {
      if (f == FrameStatus.blocked) return connBlocked;
      if (f == FrameStatus.degraded) return connDegraded;
    }
    return switch (s) {
      SensorConnectionState.disabled => connDisabled,
      SensorConnectionState.connecting => connConnecting,
      SensorConnectionState.active => connActive,
      SensorConnectionState.stale => connStale,
      SensorConnectionState.fault => connFault,
    };
  }

  String zoneKind(ZoneKind k) => switch (k) {
    ZoneKind.blindSpot => zoneKindBlindSpot,
    ZoneKind.warning => zoneKindWarning,
    ZoneKind.maneuver => zoneKindManeuver,
  };

  String dataQuality(DataQuality q) => switch (q) {
    DataQuality.sample => dataQualitySample,
    DataQuality.userMeasured => dataQualityUserMeasured,
    DataQuality.verified => dataQualityVerified,
  };

  String channel(AlertChannelType c) => switch (c) {
    AlertChannelType.visual => channelVisual,
    AlertChannelType.sound => channelSound,
    AlertChannelType.vibration => channelVibration,
    AlertChannelType.speech => channelSpeech,
    AlertChannelType.log => channelLog,
  };

  /// Risk nedeninin açıklaması ("Sağ kör noktada motosiklet" gibi).
  String reason(RiskReason r, ZoneSide s, ObjectClass c) {
    final sideText = side(s);
    final object = objectClass(c);
    return switch (r) {
      RiskReason.inBlindSpot => reasonInBlindSpot(object, sideText),
      RiskReason.approachingInBlindSpot => reasonApproachingInBlindSpot(
        object,
        sideText,
      ),
      RiskReason.maneuverTowardObject => reasonManeuverTowardObject(
        object,
        sideText,
      ),
      RiskReason.turnPathConflict => reasonTurnPathConflict(object, sideText),
      RiskReason.reversePathConflict => reasonReversePathConflict(object),
      RiskReason.collisionCourse => reasonCollisionCourse(object, sideText),
      RiskReason.closeProximity => reasonCloseProximity(object, sideText),
      RiskReason.moveOffProximity => reasonMoveOffProximity(object),
      RiskReason.inWarningZone => reasonInWarningZone(object, sideText),
      RiskReason.lowConfidence => reasonLowConfidence,
      RiskReason.predictedOnly => reasonPredictedOnly,
      RiskReason.estimatedRange => reasonEstimatedRange,
      RiskReason.sensorFault => reasonSensorFault(sideText),
      RiskReason.insufficientData => reasonInsufficientData(sideText),
    };
  }

  /// Araç geometrisi doğrulama kodlarının metni.
  String geometryError(String code) => switch (code) {
    'dimensionsMustBePositive' => errDimensionsMustBePositive,
    'wheelbaseMustBePositive' => errWheelbaseMustBePositive,
    'overhangMustNotBeNegative' => errOverhangMustNotBeNegative,
    'lengthMismatch' => errLengthMismatch,
    'turnRadiusTooSmall' => errTurnRadiusTooSmall,
    'trailerDimensionsInvalid' => errTrailerDimensionsInvalid,
    _ => code,
  };
}

/// Sayı biçimleme yardımcıları (birimler SI'dan gösterim birimine çevrilir).
class Fmt {
  static String m(double? v, {int digits = 1}) =>
      v == null ? '–' : '${v.toStringAsFixed(digits)} m';

  static String s(double? v, {int digits = 1}) =>
      v == null ? '–' : '${v.toStringAsFixed(digits)} s';

  static String speed(double? mps, {required bool kmh}) {
    if (mps == null) return '–';
    return kmh
        ? '${(mps * 3.6).toStringAsFixed(0)} km/h'
        : '${mps.toStringAsFixed(1)} m/s';
  }

  static String deg(double? rad) =>
      rad == null ? '–' : '${(rad * 180 / 3.141592653589793).round()}°';

  static String percent(double? ratio) =>
      ratio == null ? '–' : '%${(ratio * 100).round()}';

  static String time(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.day)}.${two(t.month)}.${t.year} '
        '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }
}
