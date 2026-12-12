// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'G-TECH';

  @override
  String get appSubtitle =>
      'Smart Blind Spot Detection and Risk Warning System';

  @override
  String get teamName => 'G-TECH DENEYAP Technology Team';

  @override
  String get researchBadge => 'Research prototype';

  @override
  String get researchDisclaimer =>
      'This app is an educational and research prototype. It is not a certified safety system and must not be relied on in real traffic.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get close => 'Close';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get reset => 'Reset';

  @override
  String get stepOnce => 'Step';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get exportAction => 'Export';

  @override
  String get importAction => 'Import';

  @override
  String get share => 'Share';

  @override
  String get select => 'Select';

  @override
  String get active => 'Active';

  @override
  String get all => 'All';

  @override
  String get details => 'Details';

  @override
  String get noData => 'No data';

  @override
  String get notMeasured => 'not measured';

  @override
  String get unknown => 'Unknown';

  @override
  String get syntheticTag => 'SYNTHETIC';

  @override
  String get realTag => 'REAL';

  @override
  String get sampleTag => 'SAMPLE';

  @override
  String get experimentalTag => 'EXPERIMENTAL';

  @override
  String get estimateTag => 'ESTIMATE';

  @override
  String get simulationTag => 'SIMULATION';

  @override
  String get saved => 'Saved';

  @override
  String get deleted => 'Deleted';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get confirmDeleteTitle => 'Delete?';

  @override
  String confirmDeleteBody(String name) {
    return '\"$name\" will be permanently deleted.';
  }

  @override
  String valueWithUnit(String unit, String value) {
    return '$value $unit';
  }

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navRadar => 'Radar';

  @override
  String get navSimulation => 'Simulation';

  @override
  String get navVehicles => 'Vehicles';

  @override
  String get navMore => 'More';

  @override
  String get titleDashboard => 'Main dashboard';

  @override
  String get titleVehicleProfiles => 'Vehicle profiles';

  @override
  String get titleGeometryEditor => 'Vehicle design and geometry';

  @override
  String get titleSensorLayout => 'Sensor layout';

  @override
  String get titleRadar => 'Live radar';

  @override
  String get titleSimulationLab => 'Simulation lab';

  @override
  String get titleScenarioEditor => 'Scenario editor';

  @override
  String get titleCamera => 'Camera and AI';

  @override
  String get titleSensorCenter => 'Sensor center';

  @override
  String get titleFusion => 'Sensor fusion analysis';

  @override
  String get titleTracking => 'Object tracking';

  @override
  String get titleRisk => 'Risk analysis';

  @override
  String get titleAlertHistory => 'Alert history';

  @override
  String get titleCalibration => 'Calibration center';

  @override
  String get titleTestCenter => 'Test and validation center';

  @override
  String get titleStatistics => 'Statistics';

  @override
  String get titleReports => 'Reports';

  @override
  String get titleSystemHealth => 'System health and errors';

  @override
  String get titleSettings => 'Settings';

  @override
  String get titleAbout => 'Project and team';

  @override
  String get titleMountingGuide => 'Mounting guide';

  @override
  String get titleOnboarding => 'First setup';

  @override
  String get sectionPerception => 'Perception';

  @override
  String get sectionVehicle => 'Vehicle and sensors';

  @override
  String get sectionData => 'Tests and data';

  @override
  String get sectionApp => 'Application';

  @override
  String get vehicleTypeCar => 'Car';

  @override
  String get vehicleTypeMotorcycle => 'Motorcycle';

  @override
  String get vehicleTypeMinibus => 'Minibus';

  @override
  String get vehicleTypePanelVan => 'Panel van';

  @override
  String get vehicleTypePickup => 'Pickup';

  @override
  String get vehicleTypeTruck => 'Truck';

  @override
  String get vehicleTypeBus => 'Bus';

  @override
  String get vehicleTypeTractor => 'Tractor unit';

  @override
  String get vehicleTypeTractorTrailer => 'Tractor-trailer';

  @override
  String get vehicleTypeConstructionMachine => 'Construction machine';

  @override
  String get vehicleTypeCustom => 'Custom vehicle';

  @override
  String get sensorTypeCamera => 'Camera';

  @override
  String get sensorTypeRadar => 'Radar';

  @override
  String get sensorTypeLidar => 'LiDAR';

  @override
  String get sensorTypeUltrasonic => 'Ultrasonic';

  @override
  String get sensorTypeTof => 'ToF';

  @override
  String get sensorTypeImu => 'IMU';

  @override
  String get sensorTypeGps => 'GPS/GNSS';

  @override
  String get sensorTypeMagnetometer => 'Magnetometer';

  @override
  String get sensorTypeWheelSpeed => 'Wheel speed';

  @override
  String get sensorTypeSteeringAngle => 'Steering angle';

  @override
  String get sensorTypeArticulationAngle => 'Articulation angle';

  @override
  String get sensorTypeAmbientLight => 'Ambient light';

  @override
  String get sensorTypeRain => 'Rain';

  @override
  String get sensorTypeTemperature => 'Temperature';

  @override
  String get sensorTypeHumidity => 'Humidity';

  @override
  String get sensorTypeVibration => 'Vibration';

  @override
  String get sensorTypePower => 'Power and energy';

  @override
  String get objectClassUnknown => 'Unknown object';

  @override
  String get objectClassPedestrian => 'Pedestrian';

  @override
  String get objectClassBicycle => 'Bicycle';

  @override
  String get objectClassMotorcycle => 'Motorcycle';

  @override
  String get objectClassCar => 'Car';

  @override
  String get objectClassTruck => 'Truck';

  @override
  String get objectClassBus => 'Bus';

  @override
  String get objectClassAnimal => 'Animal';

  @override
  String get objectClassStaticObstacle => 'Static obstacle';

  @override
  String get objectClassBarrier => 'Barrier';

  @override
  String get objectClassWall => 'Wall';

  @override
  String get objectClassTrafficCone => 'Traffic cone';

  @override
  String get riskNone => 'No risk';

  @override
  String get riskLow => 'Low risk';

  @override
  String get riskMedium => 'Medium risk';

  @override
  String get riskHigh => 'High risk';

  @override
  String get riskCritical => 'Critical risk';

  @override
  String get riskInsufficientData => 'Insufficient data';

  @override
  String get riskSensorFault => 'Sensor fault';

  @override
  String get sideLeft => 'Left';

  @override
  String get sideRight => 'Right';

  @override
  String get sideFront => 'Front';

  @override
  String get sideRear => 'Rear';

  @override
  String get modeFullSimulation => 'Full simulation';

  @override
  String get modePhoneSensors => 'Phone sensors';

  @override
  String get modeHybrid => 'Hybrid';

  @override
  String get modeReplay => 'Replay';

  @override
  String get modeFullSimulationDesc =>
      'All sensor data is generated in software. Needs no permissions or hardware.';

  @override
  String get modePhoneSensorsDesc =>
      'Real data is read from the phone\'s physical sensors.';

  @override
  String get modeHybridDesc =>
      'Real phone sensors and virtual sensors run together; data is labelled separately.';

  @override
  String get modeReplayDesc => 'A previously recorded session is played back.';

  @override
  String get sourcePhone => 'Phone';

  @override
  String get sourceSimulated => 'Simulated';

  @override
  String get sourceReplay => 'Replay';

  @override
  String get sourceExternal => 'External hardware';

  @override
  String reasonInBlindSpot(String object, String side) {
    return '$object in the $side blind spot';
  }

  @override
  String reasonApproachingInBlindSpot(String object, String side) {
    return '$object approaching the $side blind spot';
  }

  @override
  String reasonManeuverTowardObject(String object, String side) {
    return '$object on the maneuver side ($side)';
  }

  @override
  String reasonTurnPathConflict(String object, String side) {
    return 'Predicted turn path conflict with $object ($side)';
  }

  @override
  String reasonReversePathConflict(String object) {
    return '$object in the reversing path';
  }

  @override
  String reasonCollisionCourse(String object, String side) {
    return 'Collision course on the $side: $object';
  }

  @override
  String reasonCloseProximity(String object, String side) {
    return '$object very close on the $side';
  }

  @override
  String reasonMoveOffProximity(String object) {
    return '$object in the move-off area';
  }

  @override
  String reasonInWarningZone(String object, String side) {
    return '$object in the $side warning zone';
  }

  @override
  String get reasonLowConfidence => 'Low-confidence measurement';

  @override
  String get reasonPredictedOnly => 'Position is predicted (no measurement)';

  @override
  String get reasonEstimatedRange =>
      'Range is a camera estimate, not a measurement';

  @override
  String reasonSensorFault(String side) {
    return 'Fault in a sensor monitoring the $side';
  }

  @override
  String reasonInsufficientData(String side) {
    return 'Risk cannot be assessed due to insufficient sensor data ($side)';
  }

  @override
  String speechCritical(String side) {
    return 'Warning! Critical risk on the $side.';
  }

  @override
  String speechSensorFault(String side) {
    return 'Sensor fault on the $side.';
  }

  @override
  String get maneuverStationary => 'Stationary';

  @override
  String get maneuverStraight => 'Driving straight';

  @override
  String get maneuverTurningLeft => 'Turning left';

  @override
  String get maneuverTurningRight => 'Turning right';

  @override
  String get maneuverLaneChangeLeft => 'Changing lane left';

  @override
  String get maneuverLaneChangeRight => 'Changing lane right';

  @override
  String get maneuverReversing => 'Reversing';

  @override
  String get connDisabled => 'Disabled';

  @override
  String get connConnecting => 'Connecting';

  @override
  String get connActive => 'Active';

  @override
  String get connStale => 'Data delayed';

  @override
  String get connFault => 'No data / fault';

  @override
  String get connBlocked => 'View blocked';

  @override
  String get connDegraded => 'Degraded';

  @override
  String get zoneKindBlindSpot => 'Blind spot';

  @override
  String get zoneKindWarning => 'Warning zone';

  @override
  String get zoneKindManeuver => 'Maneuver area';

  @override
  String get dataQualitySample => 'Sample dimensions (unverified)';

  @override
  String get dataQualityUserMeasured => 'User measured';

  @override
  String get dataQualityVerified => 'Verified data';

  @override
  String get calibrationNotCalibrated => 'Not calibrated';

  @override
  String get calibrationEstimated => 'Estimated';

  @override
  String get calibrationCalibrated => 'Calibrated';

  @override
  String get onboardingWelcomeTitle => 'Welcome to G-TECH';

  @override
  String get onboardingWelcomeBody =>
      'A mobile prototype of a system that detects objects in the blind spots of different vehicle types, calculates risk and warns the driver.';

  @override
  String get onboardingSimTitle => 'Simulation first';

  @override
  String get onboardingSimBody =>
      'Radar, LiDAR, ultrasonic, IMU and GPS sensors are simulated in software. No external hardware or internet is needed.';

  @override
  String get onboardingProfilesTitle => 'One app for every vehicle';

  @override
  String get onboardingProfilesBody =>
      'Vehicle geometry, sensor positions and risk zones come from the vehicle profile. Change the profile and the radar and risk zones change with it.';

  @override
  String get onboardingSafetyTitle => 'Safety notice';

  @override
  String get onboardingAccept => 'I have read and understood';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get dashActiveProfile => 'Active vehicle profile';

  @override
  String get dashMode => 'Operating mode';

  @override
  String get dashTargets => 'Detected targets';

  @override
  String get dashSensors => 'Active sensors';

  @override
  String dashSensorsValue(String active, String total) {
    return '$active / $total';
  }

  @override
  String get dashRisk => 'Risk level';

  @override
  String get dashHealth => 'System health';

  @override
  String get dashHealthOk => 'All good';

  @override
  String dashHealthIssues(String count) {
    return '$count sensor issue(s)';
  }

  @override
  String get dashPerformance => 'Processing performance';

  @override
  String dashPerformanceValue(String hz, String ms) {
    return '$ms ms · $hz Hz';
  }

  @override
  String get dashSessionIdle => 'Session not running';

  @override
  String get dashSessionRunning => 'Session running';

  @override
  String get dashSessionPaused => 'Paused';

  @override
  String get dashSessionFinished => 'Scenario finished';

  @override
  String get dashOpenRadar => 'Open radar';

  @override
  String get dashQuickActions => 'Quick actions';

  @override
  String get dashTopRisks => 'Top risks';

  @override
  String get dashNoRisks => 'No risks reported right now.';

  @override
  String get dashEgoSpeed => 'Vehicle speed';

  @override
  String get dashScenario => 'Scenario';

  @override
  String get dashChangeProfile => 'Change profile';

  @override
  String get radarLayers => 'Layers';

  @override
  String get radarLayerZones => 'Risk zones';

  @override
  String get radarLayerCoverage => 'Sensor coverage';

  @override
  String get radarLayerRaw => 'Raw detections';

  @override
  String get radarLayerPredictions => 'Predicted paths';

  @override
  String get radarLayerTruth => 'Ground truth (simulation only)';

  @override
  String get radarLayerLanes => 'Road and lanes';

  @override
  String get radarResetView => 'Reset view';

  @override
  String get radarZoomIn => 'Zoom in';

  @override
  String get radarZoomOut => 'Zoom out';

  @override
  String get radarNoSession => 'Start a session to see radar data.';

  @override
  String radarTrackTitle(String id) {
    return 'Target #$id';
  }

  @override
  String get radarDistance => 'Distance';

  @override
  String get radarSpeed => 'Speed';

  @override
  String get radarRelativeSpeed => 'Closing speed';

  @override
  String get radarHeading => 'Heading';

  @override
  String get radarTrackAge => 'Track age';

  @override
  String get radarLastSeen => 'Last measurement';

  @override
  String get radarConfidence => 'Track confidence';

  @override
  String get radarClassConfidence => 'Class confidence';

  @override
  String get radarSensors => 'Contributing sensors';

  @override
  String get radarTtc => 'Time to collision (TTC)';

  @override
  String get radarTtcNone => 'No collision geometry';

  @override
  String get radarMinDistance => 'Predicted minimum distance';

  @override
  String get radarPositionStd => 'Position uncertainty';

  @override
  String get radarCoasting => 'Position is predicted';

  @override
  String get radarBearingAmbiguous =>
      'Bearing unknown (range-only measurement)';

  @override
  String radarScale(String meters) {
    return '$meters m';
  }

  @override
  String agoSeconds(String seconds) {
    return '$seconds s ago';
  }

  @override
  String get indicatorLeft => 'Left indicator';

  @override
  String get indicatorRight => 'Right indicator';

  @override
  String get gearReverse => 'Reverse gear';

  @override
  String get simScenario => 'Scenario';

  @override
  String get simChooseScenario => 'Choose scenario';

  @override
  String get simBuiltInScenarios => 'Built-in scenarios';

  @override
  String get simCustomScenarios => 'My scenarios';

  @override
  String get simSpeed => 'Simulation speed';

  @override
  String simSpeedValue(String factor) {
    return '$factor×';
  }

  @override
  String get simTime => 'Scenario time';

  @override
  String simTimeValue(String time, String total) {
    return '$time / $total s';
  }

  @override
  String simSeed(String seed) {
    return 'Seed: $seed';
  }

  @override
  String get simManualDrive => 'Manual drive';

  @override
  String get simManualDriveHint =>
      'When on, the values below replace the scenario\'s driving commands.';

  @override
  String get simTargetSpeed => 'Target speed';

  @override
  String get simSteering => 'Steering';

  @override
  String get simEditMode => 'Edit scene';

  @override
  String get simEditHint => 'Drag objects to move them. Tap to select.';

  @override
  String get simAddObject => 'Add object';

  @override
  String get simRemoveObject => 'Remove object';

  @override
  String get simObjectSpeed => 'Object speed';

  @override
  String get simObjectHeading => 'Object heading';

  @override
  String get simSaveScenario => 'Save as scenario';

  @override
  String get simScenarioName => 'Scenario name';

  @override
  String get simScenarioSaved => 'Scenario saved';

  @override
  String get simEnvironment => 'Environment';

  @override
  String get simLight => 'Light';

  @override
  String get simRain => 'Rain';

  @override
  String get simFog => 'Fog';

  @override
  String get simEnvironmentNote =>
      'Environment effects are illustrative; they do not represent real sensor performance.';

  @override
  String simUsesProfile(String name) {
    return 'This scenario runs with profile: $name';
  }

  @override
  String get simExpectHazard => 'Expectation: hazard alert';

  @override
  String get simExpectNoHazard => 'Expectation: no hazard alert';

  @override
  String get simExpectFault => 'Expectation: sensor fault report';

  @override
  String get simFinished => 'Scenario finished. Reset to run again.';

  @override
  String get simControls => 'Controls';

  @override
  String get vehBuiltIn => 'Built-in profile';

  @override
  String get vehCustom => 'User profile';

  @override
  String get vehSetActive => 'Set as active';

  @override
  String get vehIsActive => 'Active profile';

  @override
  String get vehNewProfile => 'New profile';

  @override
  String get vehName => 'Profile name';

  @override
  String get vehBrand => 'Brand';

  @override
  String get vehModel => 'Model';

  @override
  String get vehType => 'Vehicle type';

  @override
  String get vehLength => 'Length';

  @override
  String get vehWidth => 'Width';

  @override
  String get vehHeight => 'Height';

  @override
  String get vehWheelbase => 'Wheelbase';

  @override
  String get vehFrontOverhang => 'Front overhang';

  @override
  String get vehRearOverhang => 'Rear overhang';

  @override
  String get vehTurnRadius => 'Minimum turning radius';

  @override
  String get vehMaxSteer => 'Maximum steering angle';

  @override
  String get vehTrailer => 'Trailer';

  @override
  String get vehHasTrailer => 'Trailer attached';

  @override
  String get vehTrailerLength => 'Trailer length';

  @override
  String get vehTrailerWidth => 'Trailer width';

  @override
  String get vehKingpinToAxle => 'Kingpin-to-axle distance';

  @override
  String vehSensorCount(String count) {
    return '$count sensors';
  }

  @override
  String vehZoneCount(String count) {
    return '$count risk zones';
  }

  @override
  String vehDimensions(String length, String width) {
    return '$length × $width m';
  }

  @override
  String vehCopySuffix(String name) {
    return '$name (copy)';
  }

  @override
  String get vehBuiltInReadOnly =>
      'Built-in profiles are read-only. Duplicate one to edit it.';

  @override
  String get vehAutoZones => 'Derive risk zones from dimensions automatically';

  @override
  String get vehAutoSensors =>
      'Derive sensor layout from dimensions automatically';

  @override
  String get vehPreview => 'Preview';

  @override
  String get vehExportTitle => 'Profile JSON';

  @override
  String get vehImportTitle => 'Import profile';

  @override
  String get vehImportHint => 'Paste an exported profile JSON.';

  @override
  String vehImportInvalid(String message) {
    return 'Not a valid profile: $message';
  }

  @override
  String get vehCannotDeleteActive => 'The active profile cannot be deleted.';

  @override
  String get vehEditGeometry => 'Edit geometry';

  @override
  String get vehEditSensors => 'Edit sensors';

  @override
  String get errDimensionsMustBePositive =>
      'Dimensions must be greater than zero.';

  @override
  String get errWheelbaseMustBePositive =>
      'Wheelbase must be greater than zero.';

  @override
  String get errOverhangMustNotBeNegative => 'Overhangs cannot be negative.';

  @override
  String get errLengthMismatch =>
      'Length must equal wheelbase plus front and rear overhang.';

  @override
  String get errTurnRadiusTooSmall =>
      'Turning radius cannot be smaller than the wheelbase.';

  @override
  String get errTrailerDimensionsInvalid => 'Trailer dimensions are invalid.';

  @override
  String get errNameRequired => 'A name is required.';

  @override
  String get errInvalidNumber => 'Enter a valid number.';

  @override
  String get sensPosition => 'Position (x, y, z)';

  @override
  String get sensYaw => 'Mounting angle';

  @override
  String get sensFov => 'Field of view';

  @override
  String get sensRange => 'Range';

  @override
  String get sensMinRange => 'Minimum range';

  @override
  String get sensMaxRange => 'Maximum range';

  @override
  String get sensRate => 'Sample rate';

  @override
  String get sensLatency => 'Latency';

  @override
  String get sensNoise => 'Measurement noise';

  @override
  String get sensMissProbability => 'Miss probability';

  @override
  String get sensFalseAlarm => 'False target rate';

  @override
  String get sensBeams => 'Beam count';

  @override
  String get sensSource => 'Data source';

  @override
  String get sensLastData => 'Last data';

  @override
  String get sensLoss => 'Data loss';

  @override
  String get sensFrames => 'Frames received';

  @override
  String get sensNever => 'never';

  @override
  String get sensEnabled => 'Sensor enabled';

  @override
  String get sensNoneConfigured => 'No sensors configured.';

  @override
  String get sensNoDataVsNoTarget =>
      '\"No data\" means no measurements are arriving. If the sensor works but sees no target, the state stays \"Active\".';

  @override
  String get sensAdd => 'Add sensor';

  @override
  String get sensName => 'Sensor name';

  @override
  String get sensId => 'ID';

  @override
  String get sensCalibration => 'Calibration';

  @override
  String get alertEmpty => 'No alerts recorded yet.';

  @override
  String get alertFilterAll => 'All';

  @override
  String get alertFilterSimulated => 'Simulated';

  @override
  String get alertFilterReal => 'Real';

  @override
  String get alertClearAll => 'Clear history';

  @override
  String get alertClearConfirm => 'The entire alert history will be deleted.';

  @override
  String get alertChannels => 'Channels';

  @override
  String get channelVisual => 'Visual';

  @override
  String get channelSound => 'Sound';

  @override
  String get channelVibration => 'Vibration';

  @override
  String get channelSpeech => 'Speech';

  @override
  String get channelLog => 'Log';

  @override
  String alertTtcValue(String seconds) {
    return 'TTC $seconds s';
  }

  @override
  String alertDistanceValue(String meters) {
    return '$meters m';
  }

  @override
  String get setAppearance => 'Appearance';

  @override
  String get setTheme => 'Theme';

  @override
  String get setThemeSystem => 'System';

  @override
  String get setThemeLight => 'Light';

  @override
  String get setThemeDark => 'Dark';

  @override
  String get setLanguage => 'Language';

  @override
  String get setLanguageTr => 'Türkçe';

  @override
  String get setLanguageEn => 'English';

  @override
  String get setSpeedUnit => 'Speed unit';

  @override
  String get setAlerts => 'Alerts';

  @override
  String get setSound => 'Sound alerts';

  @override
  String get setVibration => 'Vibration';

  @override
  String get setSpeech => 'Spoken alerts';

  @override
  String get setMinLevel => 'Minimum alert level';

  @override
  String get setMinLevelHint =>
      'Risks below this level are only shown on screen.';

  @override
  String get setTestAlert => 'Test alert';

  @override
  String get setRisk => 'Risk thresholds';

  @override
  String get setRiskNote =>
      'Thresholds are experimental; they are not validated with field data and claim no regulatory compliance.';

  @override
  String get setTtcCritical => 'Critical TTC threshold';

  @override
  String get setTtcHigh => 'High-risk TTC threshold';

  @override
  String get setTtcMedium => 'Medium-risk TTC threshold';

  @override
  String get setHighDistance => 'Close-pass distance';

  @override
  String get setProximity => 'Proximity distance';

  @override
  String get setRestoreDefaults => 'Restore defaults';

  @override
  String get setPerformance => 'Performance';

  @override
  String get setPerformanceMode => 'Performance mode';

  @override
  String get setPerformanceModeHint =>
      'Lowers processing rate and drawing detail for low-end phones.';

  @override
  String get setData => 'Data and privacy';

  @override
  String get setRecordSessions => 'Record sessions';

  @override
  String get setRecordSessionsHint =>
      'Sensor data is stored for replay. Camera images are never recorded.';

  @override
  String get setRetention => 'Record retention';

  @override
  String setRetentionDays(String days) {
    return '$days days';
  }

  @override
  String get setRetentionForever => 'Forever';

  @override
  String get setStorageUsed => 'Database size';

  @override
  String get setClearHistory => 'Delete all history';

  @override
  String get setClearHistoryConfirm =>
      'Alerts, sessions, recordings and test results will be deleted. Profiles and settings are kept.';

  @override
  String get setPrivacyNote =>
      'Camera images and location data never leave the device. The app uses no account, cloud or server.';

  @override
  String get setShowOnboarding => 'Show first setup again';

  @override
  String get modeChoose => 'Choose operating mode';

  @override
  String get modeReplayHint => 'Pick a recording on the Reports screen.';

  @override
  String get modeReplayNote =>
      'Sensor data from a recorded session is being re-processed. Results carry that recording\'s data type (real / synthetic); alerts during replay are not written to history again.';

  @override
  String get replayTag => 'REPLAY';

  @override
  String get repRecordHint =>
      'When on, each session\'s sensor data is stored for replay. Camera images are never recorded.';

  @override
  String get repNoSessions => 'No sessions yet.';

  @override
  String get repSummaryOnly => 'Summary only (no frames recorded)';

  @override
  String get repRecorded => 'Recorded';

  @override
  String get repDuration => 'Duration';

  @override
  String get repFrames => 'Frames';

  @override
  String get repAlerts => 'Alerts';

  @override
  String get repMaxLevel => 'Highest level';

  @override
  String get repPlay => 'Play';

  @override
  String get repExportJson => 'Export JSON';

  @override
  String get repExportFramesCsv => 'Export frames as CSV';

  @override
  String get repExportAlertsCsv => 'Export alerts as CSV';

  @override
  String get repExportAllSessions => 'Export session summaries as CSV';

  @override
  String get repExportAllAlerts => 'Export all alerts as CSV';

  @override
  String repExported(String name, String size) {
    return '$name prepared ($size)';
  }

  @override
  String repExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get repExportNote =>
      'The file is shared only with the app you choose. The app never sends data anywhere on its own.';

  @override
  String get repDeleteConfirm =>
      'Delete this session and its recorded sensor data?';

  @override
  String get repNoFrames => 'This session has no frames to replay.';

  @override
  String repReplaying(String name) {
    return 'Replaying: $name';
  }

  @override
  String repReplayProgress(String time, String total) {
    return '$time / $total s';
  }

  @override
  String get repExitReplay => 'Exit replay';

  @override
  String get repOpenRadar => 'Watch on radar';

  @override
  String get repReplayFinished => 'End of recording.';

  @override
  String repSessionOf(String date, String mode) {
    return '$mode · $date';
  }

  @override
  String get modePhoneNote =>
      'In this mode there is no ranging sensor on the vehicle. The phone measures its own motion; with the camera on it also detects objects but can only estimate range. Zones are therefore reported as \"Insufficient data\".';

  @override
  String get anNoSession => 'Start a session to see data.';

  @override
  String get anSinceStart => 'Since session start';

  @override
  String get anFramesProcessed => 'Sensor frames processed';

  @override
  String get anFramesDroppedStale => 'Frames dropped (too old)';

  @override
  String get anFramesDroppedUnknown => 'Frames dropped (unknown sensor)';

  @override
  String get anDetections => 'Detections passed to tracking';

  @override
  String get anOutliers => 'Measurements rejected (invalid / outlier)';

  @override
  String get anSelfDetections => 'Measurements rejected (own body)';

  @override
  String get anBySensor => 'Contribution by sensor';

  @override
  String anDetectionCount(String count) {
    return '$count detections';
  }

  @override
  String get anEgoEstimate => 'Ego motion estimate';

  @override
  String get anEgoFromSensors => 'Estimated from sensors';

  @override
  String get anYawRate => 'Yaw rate';

  @override
  String get anManeuver => 'Maneuver';

  @override
  String get anConfidence => 'Confidence';

  @override
  String get anTracks => 'Tracks';

  @override
  String anTracksSummary(String coasting, String confirmed, String tentative) {
    return '$confirmed confirmed · $tentative tentative · $coasting coasting';
  }

  @override
  String get anFusionNote =>
      'Each sensor contributes only what it actually measures: radar position and radial speed, LiDAR and ultrasonic position, camera class and bearing. Real and synthetic measurements are never merged into one track.';

  @override
  String get anNoTracks => 'No targets are being tracked right now.';

  @override
  String get anConfirmed => 'Confirmed';

  @override
  String get anTentative => 'Tentative';

  @override
  String get anPosition => 'Position (x forward, y left)';

  @override
  String get anVelocity => 'Velocity (over ground)';

  @override
  String get anRelVelocity => 'Relative velocity (to vehicle)';

  @override
  String get anVelocityStd => 'Velocity uncertainty';

  @override
  String get anHits => 'Measurement count';

  @override
  String anXY(String x, String y) {
    return 'x $x · y $y';
  }

  @override
  String anMpsXY(String x, String y) {
    return 'x $x · y $y m/s';
  }

  @override
  String get anBySide => 'By side';

  @override
  String get anAssessments => 'Assessments';

  @override
  String get anNoAssessments => 'No assessments right now.';

  @override
  String get anZoneLevel => 'Zone level';

  @override
  String get anCurrentDistance => 'Current distance (body to body)';

  @override
  String get anClosingSpeed => 'Closing speed';

  @override
  String get anTimeOfMinDistance => 'Time to closest approach';

  @override
  String get anZones => 'Zones';

  @override
  String get anRiskNote =>
      'Risk thresholds are experimental and not validated with field data. The risk engine never sees the simulation\'s ground truth; it only uses tracks derived from sensor data.';

  @override
  String get camPrivacy =>
      'Images are processed only on this device, in memory. They are not saved or sent anywhere. No audio is recorded.';

  @override
  String get camModeRequired =>
      'The camera is only used in \"Phone sensors\" and \"Hybrid\" modes.';

  @override
  String get camUseInSession => 'Detect objects with the camera';

  @override
  String get camUseInSessionDesc =>
      'Camera permission is requested when the session starts. The camera turns off when the session is paused.';

  @override
  String get camStartHint => 'Start the session to turn the camera on.';

  @override
  String get camOpening => 'Opening camera…';

  @override
  String get camAccessDenied =>
      'Camera permission was not granted. The camera is not used; the rest of the app keeps working.';

  @override
  String get camAccessUnavailable => 'The camera or the model is unavailable.';

  @override
  String get camModel => 'Model';

  @override
  String get camFps => 'Inference rate';

  @override
  String camFpsValue(String fps) {
    return '$fps fps';
  }

  @override
  String get camLatency => 'Latency per frame';

  @override
  String camMsValue(String ms) {
    return '$ms ms';
  }

  @override
  String get camFrames => 'Frames processed';

  @override
  String get camError => 'Last error';

  @override
  String get camDetections => 'Detected objects';

  @override
  String get camNoDetections => 'No relevant object in the last frame.';

  @override
  String get camThreshold => 'Minimum confidence';

  @override
  String get camBearing => 'Bearing';

  @override
  String camRangeEstimate(String meters) {
    return '≈ $meters m (estimate)';
  }

  @override
  String get camNoRangeEstimate => 'no range estimate';

  @override
  String get camAssumptionNote =>
      'The camera\'s position on the vehicle (rear, centred, facing backwards) and its field of view are assumptions; they are not calibrated. Range is a rough estimate from the object\'s typical height, not a measurement. The accuracy of the model\'s results has not been measured in this app.';

  @override
  String get camHybridNote =>
      'In hybrid mode camera detections are only shown on this screen; they are not merged with tracks from the virtual sensors.';

  @override
  String get modeHybridNote =>
      'The simulation runs unchanged. The phone\'s real sensors are read separately and labelled REAL; they are not mixed into the virtual vehicle\'s motion.';

  @override
  String get modeNoSimulation =>
      'This mode does not use the simulation. Scenario and scene controls are disabled.';

  @override
  String get phoneLiveTitle => 'Phone sensors (live)';

  @override
  String get phoneAccel => 'Accelerometer (device axes)';

  @override
  String get phoneGyro => 'Gyroscope (device axes)';

  @override
  String get phoneYawRate => 'Yaw rate (vertical axis)';

  @override
  String get phoneGpsSpeed => 'GPS speed';

  @override
  String get phoneGpsAccuracy => 'Position accuracy';

  @override
  String get phoneLocation => 'Location access';

  @override
  String get phoneLocationGranted => 'Granted';

  @override
  String get phoneLocationDenied => 'No permission — GPS not used';

  @override
  String get phoneLocationServiceOff => 'Location service is off';

  @override
  String get phoneLocationNotAsked => 'Will be asked when the session starts';

  @override
  String get phoneMountNote =>
      'The phone\'s forward direction is not calibrated; acceleration and gyroscope values are in device axes. It can be measured in the calibration center.';

  @override
  String vec3Value(String x, String y, String z) {
    return 'x $x · y $y · z $z';
  }

  @override
  String radPerSec(String value) {
    return '$value rad/s';
  }

  @override
  String get aboutProject => 'Project';

  @override
  String get aboutProjectBody =>
      'G-TECH is a smart blind spot detection and risk warning system adaptable to all vehicle types. Instead of one app per vehicle it uses a shared core and dynamic vehicle profiles.';

  @override
  String get aboutTeam => 'Team';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutPrinciples => 'Development principles';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get aboutLimitations => 'Limitations';

  @override
  String get aboutLimitationsBody =>
      'It does not act on brakes, throttle or steering. A single phone camera cannot see every blind spot. Range from a monocular image is only an estimate. Simulation results do not represent real-world performance. Compliance with regulations such as UNECE R151/R159 has not been verified.';

  @override
  String get tstNote =>
      'Scenarios run headless; metrics are computed against the simulation\'s reference (ground truth) data. Results belong to synthetic data and do not represent real-world performance. Runs use the current (experimental) risk thresholds from settings.';

  @override
  String get tstRunAll => 'Run all';

  @override
  String get tstRunOne => 'Run scenario';

  @override
  String tstProgress(String done, String name, String total) {
    return '$done / $total · $name';
  }

  @override
  String get tstProfileOwn => 'Scenario\'s vehicle';

  @override
  String get tstProfileActive => 'Active profile';

  @override
  String get tstPassed => 'Passed';

  @override
  String get tstFailed => 'Failed';

  @override
  String get tstNoExpectation => 'No expectation';

  @override
  String get tstNotRun => 'Not run yet';

  @override
  String tstRunError(String error) {
    return 'Could not run: $error';
  }

  @override
  String tstBatchDone(String count) {
    return '$count scenario(s) run';
  }

  @override
  String get tstLastRun => 'Last run';

  @override
  String get tstProfile => 'Vehicle profile';

  @override
  String get tstPrecision => 'Precision';

  @override
  String get tstRecall => 'Recall';

  @override
  String get tstF1 => 'F1';

  @override
  String get tstCounts => 'True / false / missed';

  @override
  String get tstPositionMae => 'Position error (mean)';

  @override
  String get tstVelocityMae => 'Velocity error (mean)';

  @override
  String get tstFirstHazard => 'First hazard alert';

  @override
  String get tstReferenceHazard => 'Reference hazard time';

  @override
  String get tstAlertDelay => 'Alert delay';

  @override
  String get tstFalseAlarm => 'False alarm rate';

  @override
  String get tstIdSwitches => 'ID switches';

  @override
  String get tstMaxLevels => 'Highest levels';

  @override
  String get tstCompute => 'Compute time';

  @override
  String get tstSeed => 'Seed';

  @override
  String get tstFailExpectedHazard => 'Expected hazard alert was not raised';

  @override
  String get tstFailUnexpectedHazard => 'An unexpected hazard alert was raised';

  @override
  String get tstFailExpectedSide => 'No alert on the expected side';

  @override
  String get tstFailExpectedFault => 'Expected sensor fault was not reported';

  @override
  String get tstExportCsv => 'Export results as CSV';

  @override
  String get tstExportJson => 'Export results as JSON';

  @override
  String get tstClear => 'Delete test results';

  @override
  String get tstClearConfirm => 'All stored test results will be deleted.';

  @override
  String get statTestsTitle => 'Scenario tests';

  @override
  String get statNoTests =>
      'No tests have been run yet. Metrics are computed only from scenarios run in the test center.';

  @override
  String get statOpenTests => 'Open test center';

  @override
  String statLatestNote(String cases, String runs) {
    return 'Figures use the newest run of each scenario and vehicle pair ($cases cases; $runs stored runs in total).';
  }

  @override
  String get statMeanPositionMae => 'Mean position error';

  @override
  String get statMeanVelocityMae => 'Mean velocity error';

  @override
  String get statMeanDelay => 'Mean alert delay';

  @override
  String get statMeanFalseAlarm => 'Mean false alarm rate';

  @override
  String get statPerScenario => 'Precision and recall per scenario';

  @override
  String get statAlertsTitle => 'Alert history';

  @override
  String get statLevel => 'Level';

  @override
  String get statTotal => 'Total';

  @override
  String get statNoAlerts => 'No alerts recorded.';

  @override
  String get statSessionsTitle => 'Sessions';

  @override
  String get statSessionCount => 'Sessions';

  @override
  String get statTotalDuration => 'Total duration';

  @override
  String get statRealOrHybrid => 'Real / hybrid';

  @override
  String get statSimulation => 'Simulation';

  @override
  String get statRealTitle => 'Real-data accuracy';

  @override
  String get statRealNote =>
      'No verified reference exists for real sensor data, so precision, recall or success rate is not computed. Real-data figures on this screen are record counts only.';

  @override
  String get hlthDatabase => 'Database';

  @override
  String get hlthDbOk => 'Working';

  @override
  String get hlthDbMemory =>
      'Could not be opened — data is kept in memory only and is lost when the app closes';

  @override
  String get hlthState => 'State';

  @override
  String get hlthLoop => 'Perception loop';

  @override
  String get hlthTickRate => 'Loop rate';

  @override
  String get hlthPipelineTime => 'Pipeline time (last cycle)';

  @override
  String get hlthSessionTime => 'Session time';

  @override
  String get hlthSensors => 'Sensors';

  @override
  String get hlthSensorTotal => 'Configured sensors';

  @override
  String get hlthSensorActive => 'Active';

  @override
  String get hlthSensorStale => 'Stale data';

  @override
  String get hlthSensorFault => 'Faulty';

  @override
  String get hlthSensorOther => 'Disabled or connecting';

  @override
  String get hlthNoSession =>
      'The session has not advanced yet; sensor state is unknown.';

  @override
  String hlthFaultList(String list) {
    return 'Faulty: $list';
  }

  @override
  String get hlthRecords => 'Stored records';

  @override
  String get hlthAlertCount => 'Alerts';

  @override
  String get hlthSessionCount => 'Sessions';

  @override
  String get hlthFrameCount => 'Sensor frames';

  @override
  String get hlthTestCount => 'Test results';

  @override
  String get hlthLogs => 'Event log';

  @override
  String get hlthNoLogs => 'No log entries.';

  @override
  String get hlthClearLogs => 'Clear log';

  @override
  String get hlthRefresh => 'Refresh';

  @override
  String get layNote =>
      'Drag a sensor on the drawing or edit it with the controls below. On the drawing +X (forward) is up and +Y (left) is left.';

  @override
  String get layBuiltIn =>
      'The layout of built-in profiles cannot be changed. Create a copy to edit it.';

  @override
  String get layMakeCopy => 'Create editable copy';

  @override
  String get layAdd => 'Add sensor';

  @override
  String get layResetAuto => 'Back to automatic layout';

  @override
  String get layResetConfirm =>
      'All manual layout changes will be discarded and sensors will be derived from the vehicle dimensions again.';

  @override
  String get layAuto =>
      'Layout is derived automatically from the vehicle dimensions';

  @override
  String get layManual => 'Layout was edited manually';

  @override
  String get layUnsaved => 'There are unsaved changes';

  @override
  String get layNoSelection => 'Select a sensor to edit it.';

  @override
  String get layName => 'Name';

  @override
  String get layPosX => 'Longitudinal position (X, forward +)';

  @override
  String get layPosY => 'Lateral position (Y, left +)';

  @override
  String get layHeight => 'Height above ground';

  @override
  String get layYaw => 'Facing direction (0° forward, left +)';

  @override
  String get layFov => 'Field of view';

  @override
  String get layMaxRange => 'Maximum range';

  @override
  String get layEnabled => 'Enabled';

  @override
  String layNewName(String n, String type) {
    return '$type $n';
  }

  @override
  String get layCoverage => 'Zone coverage';

  @override
  String get layCoverageNote =>
      'Geometric only: sensor position, direction, field of view and range are used. Occlusion by the body or trailer and real detection performance are not included.';

  @override
  String layZoneLabel(String kind, String side) {
    return '$kind · $side';
  }

  @override
  String layErrDuplicate(String name) {
    return '$name: duplicate sensor id';
  }

  @override
  String get layErrName => 'A sensor has an empty name';

  @override
  String layErrNumber(String name) {
    return '$name: invalid number';
  }

  @override
  String layErrOutside(String name) {
    return '$name: outside the vehicle body';
  }

  @override
  String layErrHeight(String name) {
    return '$name: height exceeds the vehicle height';
  }

  @override
  String layErrFov(String name) {
    return '$name: field of view must be within 0–360°';
  }

  @override
  String layErrRange(String name) {
    return '$name: inconsistent range values';
  }

  @override
  String layErrRate(String name) {
    return '$name: rate must be greater than zero';
  }

  @override
  String get calNote =>
      'Calibration values are filled only when these steps are performed; anything not done stays \"not calibrated\". The procedures have not been verified in a real vehicle.';

  @override
  String get calMountTitle => 'Phone mounting';

  @override
  String get calStationary => 'Calibrate while stationary';

  @override
  String get calStationaryHint =>
      'Start while the vehicle is stopped and the phone is fixed in its holder. Do not touch the phone for 3 seconds. Tilt and gyroscope bias are measured.';

  @override
  String get calForward => 'Learn forward direction';

  @override
  String get calForwardHint =>
      'A passenger should start this while the vehicle accelerates steadily in a straight line. The direction of the 3-second mean acceleration is taken as \"forward\". The driver must not operate the phone while driving.';

  @override
  String get calCapturing => 'Measuring…';

  @override
  String get calStatus => 'Status';

  @override
  String get calTilt => 'Screen angle from vertical';

  @override
  String get calRoll => 'Sideways roll';

  @override
  String get calGravity => 'Measured gravity';

  @override
  String get calGyroBias => 'Gyroscope bias';

  @override
  String get calForwardState => 'Forward direction';

  @override
  String get calForwardKnown => 'Measured';

  @override
  String get calForwardUnknown =>
      'Not measured — longitudinal / lateral acceleration is not computed';

  @override
  String get calMeasuredAt => 'Measured at';

  @override
  String calDegPerSec(String value) {
    return '$value °/s';
  }

  @override
  String calAccelValue(String value) {
    return '$value m/s²';
  }

  @override
  String get calResetMount => 'Clear mounting calibration';

  @override
  String get calFailNoSamples =>
      'Not enough sensor data arrived. The device needs an accelerometer and a gyroscope.';

  @override
  String get calFailMoving =>
      'The phone moved during the measurement. Fix it in place and try again.';

  @override
  String get calFailGravity =>
      'Measured gravity is outside the expected range; the accelerometer does not look reliable.';

  @override
  String get calFailWeak =>
      'Horizontal acceleration is too weak. Try while the vehicle is clearly accelerating.';

  @override
  String get calDone => 'Calibration saved';

  @override
  String get calCameraTitle => 'Camera position';

  @override
  String get calCameraHint =>
      'Measure and enter where the phone camera sits on the vehicle. If not entered, an assumption is used: at the rear, centred, facing backwards.';

  @override
  String get calAssumed => 'ASSUMED';

  @override
  String get calUserEntered => 'USER ENTERED';

  @override
  String get calCameraFov => 'Horizontal field of view';

  @override
  String get calCameraSave => 'Save camera position';

  @override
  String get calCameraReset => 'Back to assumption';

  @override
  String get phoneLongAccel => 'Longitudinal acceleration (forward +)';

  @override
  String get phoneLatAccel => 'Lateral acceleration (left +)';

  @override
  String get phoneNeedsForward => 'forward direction not calibrated';

  @override
  String get mntDisclaimer =>
      'These suggestions are a SAMPLE layout derived from the dimensions in the vehicle profile. They are not verified mounting instructions for any specific vehicle or product; real sensor performance and legal compliance have not been tested. Installation must be done by a competent person following the vehicle and sensor manufacturers\' instructions.';

  @override
  String mntFor(String name, String type) {
    return '$name · $type';
  }

  @override
  String get mntLayoutTitle => 'Suggested layout';

  @override
  String get mntOpenEditor => 'Open layout editor';

  @override
  String get mntSensorsTitle => 'Mounting per sensor';

  @override
  String get mntPosition => 'Position';

  @override
  String mntFromRear(String d) {
    return '$d m forward of the rear end';
  }

  @override
  String mntBehindRear(String d) {
    return '$d m behind the rear end';
  }

  @override
  String mntFromFront(String d) {
    return '$d m back from the front end';
  }

  @override
  String mntAheadFront(String d) {
    return '$d m ahead of the front end';
  }

  @override
  String get mntAtRearEnd => 'at the rear end';

  @override
  String get mntAtFrontEnd => 'at the front end';

  @override
  String get mntLateral => 'Lateral';

  @override
  String get mntCenter => 'on the centreline';

  @override
  String mntLeftOfCenter(String d) {
    return '$d m left of the centreline';
  }

  @override
  String mntRightOfCenter(String d) {
    return '$d m right of the centreline';
  }

  @override
  String mntOutside(String d) {
    return '$d m outside the body edge (mirror or bracket)';
  }

  @override
  String get mntHeight => 'Height above ground';

  @override
  String get mntFacing => 'Facing';

  @override
  String mntFacingValue(String deg, String dir) {
    return '$dir ($deg°)';
  }

  @override
  String get mntDirForward => 'forward';

  @override
  String get mntDirForwardLeft => 'forward-left';

  @override
  String get mntDirLeft => 'left';

  @override
  String get mntDirRearLeft => 'rear-left';

  @override
  String get mntDirRear => 'rear';

  @override
  String get mntDirRearRight => 'rear-right';

  @override
  String get mntDirRight => 'right';

  @override
  String get mntDirForwardRight => 'forward-right';

  @override
  String get mntFovRange => 'Field of view / range';

  @override
  String mntFovRangeValue(String fov, String range) {
    return '$fov° / $range m';
  }

  @override
  String get mntCovers => 'Zones it sees';

  @override
  String get mntCoversNone =>
      'does not see any zone to a meaningful extent on its own';

  @override
  String mntZoneRatio(String percent, String zone) {
    return '$zone $percent';
  }

  @override
  String get mntCoverageTitle => 'Zone coverage of the suggested layout';

  @override
  String get mntTypeTitle => 'General guidance by sensor type';

  @override
  String get mntRadarTips =>
      'There must be no metal part, licence plate or metallic paint layer in front of a radar; it may sit behind a plastic bumper. The sensor axis should be parallel to the ground and fixed so it cannot vibrate. Two radars on the same frequency should not face each other.';

  @override
  String get mntUltrasonicTips =>
      'The face of an ultrasonic sensor must stay exposed; mud, snow and paint disturb the measurement. Mounting too close to the ground can make the road look like an obstacle. Neighbouring sensors must be spaced so they do not pick up each other\'s echo.';

  @override
  String get mntLidarTips =>
      'No body part should be inside the LiDAR\'s field of view; the window must be kept clean. Rain, fog and dust reduce range. Eye-safety class and mounting height must be confirmed from the manufacturer\'s documentation.';

  @override
  String get mntCameraTips =>
      'The camera lens must be clean, must not look straight into the sun and must not vibrate. A camera gives direction and class; it does not measure distance. Performance drops at night and against the light. Recording or sharing images is subject to the applicable privacy rules.';

  @override
  String get mntPhoneTitle => 'Placing the phone';

  @override
  String get mntPhoneTips =>
      'The phone must sit in a firm holder that does not block the driver\'s view of the road or the airbag deployment areas. After fitting the holder, run the stationary measurement in the calibration center and repeat it if the phone is moved. A single phone camera only sees the direction it faces; it cannot cover every blind spot. The driver must not operate the phone while driving.';

  @override
  String get mntSafetyTitle => 'Safety and limits';

  @override
  String get mntSafety1 =>
      'This app does not act on brakes, throttle or steering; its alerts do not replace the driver\'s own check with mirrors and a direct look.';

  @override
  String get mntSafety2 =>
      'Connections to the vehicle\'s electrical system must be fused, and the wiring of the vehicle\'s own safety systems must not be touched.';

  @override
  String get mntSafety3 =>
      'Drilling the body or adding parts may affect the vehicle\'s warranty, inspection approval and insurance; check the applicable rules first.';

  @override
  String get mntSafety4 =>
      'External sensor hardware (DENEYAP / ESP32) exists in this version only as a software interface; it has not been tested with real hardware.';

  @override
  String get titleHardware => 'External hardware';

  @override
  String get hwDisclaimer =>
      'This version has NO real hardware link. The line protocol and software interface for DENEYAP / ESP32 are ready; no BLE, Wi-Fi or USB transport is implemented and nothing was tried with a real board.';

  @override
  String get hwMockTag => 'MOCK HARDWARE';

  @override
  String get hwMockSwitch => 'Mock hardware node';

  @override
  String get hwMockSwitchHint =>
      'Simulation frames are passed through the line protocol. Data stays synthetic.';

  @override
  String get hwFaultSwitch => 'Inject line errors';

  @override
  String get hwFaultSwitchHint =>
      'About 5% of lines are deliberately corrupted, dropped or duplicated.';

  @override
  String get hwNeedsSim =>
      'The mock node only runs in modes that use the simulation (full simulation, hybrid).';

  @override
  String get hwStatus => 'Link status';

  @override
  String get hwNotActive => 'No external hardware link in use.';

  @override
  String get hwConnected => 'Connected';

  @override
  String get hwDisconnected => 'Not connected';

  @override
  String get hwWaitingHello => 'Waiting for handshake';

  @override
  String get hwTransport => 'Transport';

  @override
  String get hwNode => 'Node';

  @override
  String get hwFirmware => 'Firmware';

  @override
  String get hwProtocol => 'Protocol';

  @override
  String get hwClockOffset => 'Clock offset';

  @override
  String get hwAnnounced => 'Announced sensors';

  @override
  String get hwLines => 'Lines received';

  @override
  String get hwAccepted => 'Frames accepted';

  @override
  String get hwRejected => 'Lines rejected';

  @override
  String get hwLost => 'Lost frames (sequence gaps)';

  @override
  String get hwLastError => 'Last error';

  @override
  String get hwNoError => 'None';

  @override
  String get hwRejectReasons => 'Reject reasons';

  @override
  String get hwErrMalformed => 'Malformed';

  @override
  String get hwErrTooLong => 'Line too long';

  @override
  String get hwErrChecksum => 'Checksum mismatch';

  @override
  String get hwErrVersion => 'Unsupported protocol version';

  @override
  String get hwErrType => 'Unknown line type';

  @override
  String get hwErrPayload => 'Bad or incomplete payload';

  @override
  String get hwErrNoHandshake => 'Frame before handshake';

  @override
  String get hwErrUnknownSensor => 'Sensor not in profile';

  @override
  String get hwErrTypeMismatch => 'Sensor type mismatch';

  @override
  String get hwErrOutOfOrder => 'Out of order or duplicate';

  @override
  String get hwErrTimestamp => 'Invalid timestamp';

  @override
  String get hwProtocolTitle => 'Protocol summary';

  @override
  String get hwProtocolBody =>
      'Each line: \$GT1,<type>,<JSON>*HH. Type H is the handshake, F a sensor frame. HH is the XOR checksum of the bytes between \$ and *. Units are SI. Sensor poses do not come from the board; the vehicle profile layout is used. Details: docs/SENSOR_PROTOCOL.md.';

  @override
  String get hwStartHint => 'Counters advance once a session is started.';
}
