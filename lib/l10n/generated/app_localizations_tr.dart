// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'G-TECH';

  @override
  String get appSubtitle => 'Akıllı Kör Nokta Algılama ve Risk Uyarı Sistemi';

  @override
  String get teamName => 'G-TECH DENEYAP Teknoloji Takımı';

  @override
  String get researchBadge => 'Araştırma prototipi';

  @override
  String get researchDisclaimer =>
      'Bu uygulama eğitim ve araştırma prototipidir. Sertifikalı bir güvenlik sistemi değildir; gerçek trafikte güvenlik amacıyla kullanılmamalıdır.';

  @override
  String get ok => 'Tamam';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get duplicate => 'Kopyala';

  @override
  String get close => 'Kapat';

  @override
  String get start => 'Başlat';

  @override
  String get stop => 'Durdur';

  @override
  String get pause => 'Duraklat';

  @override
  String get resume => 'Devam et';

  @override
  String get reset => 'Sıfırla';

  @override
  String get stepOnce => 'Adım at';

  @override
  String get next => 'İleri';

  @override
  String get back => 'Geri';

  @override
  String get done => 'Bitti';

  @override
  String get add => 'Ekle';

  @override
  String get remove => 'Kaldır';

  @override
  String get exportAction => 'Dışa aktar';

  @override
  String get importAction => 'İçe al';

  @override
  String get share => 'Paylaş';

  @override
  String get select => 'Seç';

  @override
  String get active => 'Etkin';

  @override
  String get all => 'Tümü';

  @override
  String get details => 'Ayrıntılar';

  @override
  String get noData => 'Veri yok';

  @override
  String get notMeasured => 'ölçülmedi';

  @override
  String get unknown => 'Bilinmiyor';

  @override
  String get syntheticTag => 'SENTETİK';

  @override
  String get realTag => 'GERÇEK';

  @override
  String get sampleTag => 'ÖRNEK';

  @override
  String get experimentalTag => 'DENEYSEL';

  @override
  String get estimateTag => 'TAHMİN';

  @override
  String get simulationTag => 'SİMÜLASYON';

  @override
  String get saved => 'Kaydedildi';

  @override
  String get deleted => 'Silindi';

  @override
  String get copiedToClipboard => 'Panoya kopyalandı';

  @override
  String errorWithMessage(String message) {
    return 'Hata: $message';
  }

  @override
  String get confirmDeleteTitle => 'Silinsin mi?';

  @override
  String confirmDeleteBody(String name) {
    return '\"$name\" kalıcı olarak silinecek.';
  }

  @override
  String valueWithUnit(String unit, String value) {
    return '$value $unit';
  }

  @override
  String get navDashboard => 'Panel';

  @override
  String get navRadar => 'Radar';

  @override
  String get navSimulation => 'Simülasyon';

  @override
  String get navVehicles => 'Araçlar';

  @override
  String get navMore => 'Diğer';

  @override
  String get titleDashboard => 'Ana kontrol paneli';

  @override
  String get titleVehicleProfiles => 'Araç profilleri';

  @override
  String get titleGeometryEditor => 'Araç tasarımı ve geometri';

  @override
  String get titleSensorLayout => 'Sensör yerleşimi';

  @override
  String get titleRadar => 'Canlı radar';

  @override
  String get titleSimulationLab => 'Simülasyon laboratuvarı';

  @override
  String get titleScenarioEditor => 'Senaryo oluşturma';

  @override
  String get titleCamera => 'Kamera ve yapay zekâ';

  @override
  String get titleSensorCenter => 'Sensör yönetim merkezi';

  @override
  String get titleFusion => 'Sensör füzyonu analizi';

  @override
  String get titleTracking => 'Nesne takibi';

  @override
  String get titleRisk => 'Risk analizi';

  @override
  String get titleAlertHistory => 'Uyarı geçmişi';

  @override
  String get titleCalibration => 'Kalibrasyon merkezi';

  @override
  String get titleTestCenter => 'Test ve doğrulama merkezi';

  @override
  String get titleStatistics => 'İstatistikler';

  @override
  String get titleReports => 'Rapor yönetimi';

  @override
  String get titleSystemHealth => 'Sistem sağlığı ve hatalar';

  @override
  String get titleSettings => 'Ayarlar';

  @override
  String get titleAbout => 'Proje ve ekip';

  @override
  String get titleMountingGuide => 'Teknik montaj rehberi';

  @override
  String get titleOnboarding => 'İlk kurulum';

  @override
  String get sectionPerception => 'Algılama';

  @override
  String get sectionVehicle => 'Araç ve sensörler';

  @override
  String get sectionData => 'Test ve veriler';

  @override
  String get sectionApp => 'Uygulama';

  @override
  String get vehicleTypeCar => 'Otomobil';

  @override
  String get vehicleTypeMotorcycle => 'Motosiklet';

  @override
  String get vehicleTypeMinibus => 'Minibüs';

  @override
  String get vehicleTypePanelVan => 'Panelvan';

  @override
  String get vehicleTypePickup => 'Kamyonet';

  @override
  String get vehicleTypeTruck => 'Kamyon';

  @override
  String get vehicleTypeBus => 'Otobüs';

  @override
  String get vehicleTypeTractor => 'Çekici';

  @override
  String get vehicleTypeTractorTrailer => 'Treylerli araç';

  @override
  String get vehicleTypeConstructionMachine => 'İş makinesi';

  @override
  String get vehicleTypeCustom => 'Özel araç';

  @override
  String get sensorTypeCamera => 'Kamera';

  @override
  String get sensorTypeRadar => 'Radar';

  @override
  String get sensorTypeLidar => 'LiDAR';

  @override
  String get sensorTypeUltrasonic => 'Ultrasonik';

  @override
  String get sensorTypeTof => 'ToF';

  @override
  String get sensorTypeImu => 'IMU';

  @override
  String get sensorTypeGps => 'GPS/GNSS';

  @override
  String get sensorTypeMagnetometer => 'Manyetometre';

  @override
  String get sensorTypeWheelSpeed => 'Tekerlek hızı';

  @override
  String get sensorTypeSteeringAngle => 'Direksiyon açısı';

  @override
  String get sensorTypeArticulationAngle => 'Mafsal açısı';

  @override
  String get sensorTypeAmbientLight => 'Ortam ışığı';

  @override
  String get sensorTypeRain => 'Yağmur';

  @override
  String get sensorTypeTemperature => 'Sıcaklık';

  @override
  String get sensorTypeHumidity => 'Nem';

  @override
  String get sensorTypeVibration => 'Titreşim';

  @override
  String get sensorTypePower => 'Güç ve enerji';

  @override
  String get objectClassUnknown => 'Bilinmeyen nesne';

  @override
  String get objectClassPedestrian => 'Yaya';

  @override
  String get objectClassBicycle => 'Bisiklet';

  @override
  String get objectClassMotorcycle => 'Motosiklet';

  @override
  String get objectClassCar => 'Otomobil';

  @override
  String get objectClassTruck => 'Kamyon';

  @override
  String get objectClassBus => 'Otobüs';

  @override
  String get objectClassAnimal => 'Hayvan';

  @override
  String get objectClassStaticObstacle => 'Sabit engel';

  @override
  String get objectClassBarrier => 'Bariyer';

  @override
  String get objectClassWall => 'Duvar';

  @override
  String get objectClassTrafficCone => 'Trafik konisi';

  @override
  String get riskNone => 'Risk yok';

  @override
  String get riskLow => 'Düşük risk';

  @override
  String get riskMedium => 'Orta risk';

  @override
  String get riskHigh => 'Yüksek risk';

  @override
  String get riskCritical => 'Kritik risk';

  @override
  String get riskInsufficientData => 'Veri yetersiz';

  @override
  String get riskSensorFault => 'Sensör arızası';

  @override
  String get sideLeft => 'Sol';

  @override
  String get sideRight => 'Sağ';

  @override
  String get sideFront => 'Ön';

  @override
  String get sideRear => 'Arka';

  @override
  String get modeFullSimulation => 'Tam simülasyon';

  @override
  String get modePhoneSensors => 'Telefon sensörleri';

  @override
  String get modeHybrid => 'Hibrit';

  @override
  String get modeReplay => 'Kayıt oynatma';

  @override
  String get modeFullSimulationDesc =>
      'Bütün sensör verileri yazılımla üretilir. İzin ve donanım gerektirmez.';

  @override
  String get modePhoneSensorsDesc =>
      'Telefonun fiziksel sensörlerinden gerçek veri okunur.';

  @override
  String get modeHybridDesc =>
      'Gerçek telefon sensörleri ve sanal sensörler birlikte çalışır; veriler ayrı işaretlenir.';

  @override
  String get modeReplayDesc =>
      'Önceden kaydedilmiş bir oturum yeniden oynatılır.';

  @override
  String get sourcePhone => 'Telefon';

  @override
  String get sourceSimulated => 'Simülasyon';

  @override
  String get sourceReplay => 'Kayıt';

  @override
  String get sourceExternal => 'Harici donanım';

  @override
  String reasonInBlindSpot(String object, String side) {
    return '$side kör noktada $object';
  }

  @override
  String reasonApproachingInBlindSpot(String object, String side) {
    return '$side kör noktaya yaklaşan $object';
  }

  @override
  String reasonManeuverTowardObject(String object, String side) {
    return 'Manevra yönünde ($side) $object var';
  }

  @override
  String reasonTurnPathConflict(String object, String side) {
    return 'Dönüş alanı ile $object konumunun tahmini kesişimi ($side)';
  }

  @override
  String reasonReversePathConflict(String object) {
    return 'Geri manevra yolunda $object';
  }

  @override
  String reasonCollisionCourse(String object, String side) {
    return '$side tarafta çarpışma geometrisi: $object';
  }

  @override
  String reasonCloseProximity(String object, String side) {
    return '$side tarafta çok yakın $object';
  }

  @override
  String reasonMoveOffProximity(String object) {
    return 'Kalkış alanında $object';
  }

  @override
  String reasonInWarningZone(String object, String side) {
    return '$side uyarı bölgesinde $object';
  }

  @override
  String get reasonLowConfidence => 'Düşük güvenilirlikli ölçüm';

  @override
  String get reasonPredictedOnly => 'Konum tahmine dayanıyor (ölçüm yok)';

  @override
  String get reasonEstimatedRange => 'Mesafe ölçüm değil, kamera tahmini';

  @override
  String reasonSensorFault(String side) {
    return '$side tarafı izleyen sensörde arıza';
  }

  @override
  String reasonInsufficientData(String side) {
    return 'Yetersiz sensör verisi nedeniyle risk değerlendirilemiyor ($side)';
  }

  @override
  String speechCritical(String side) {
    return 'Dikkat! $side tarafta kritik risk.';
  }

  @override
  String speechSensorFault(String side) {
    return '$side sensöründe arıza.';
  }

  @override
  String get maneuverStationary => 'Duruyor';

  @override
  String get maneuverStraight => 'Düz ilerliyor';

  @override
  String get maneuverTurningLeft => 'Sola dönüyor';

  @override
  String get maneuverTurningRight => 'Sağa dönüyor';

  @override
  String get maneuverLaneChangeLeft => 'Sola şerit değiştiriyor';

  @override
  String get maneuverLaneChangeRight => 'Sağa şerit değiştiriyor';

  @override
  String get maneuverReversing => 'Geri gidiyor';

  @override
  String get connDisabled => 'Kapalı';

  @override
  String get connConnecting => 'Bağlanıyor';

  @override
  String get connActive => 'Etkin';

  @override
  String get connStale => 'Veri gecikiyor';

  @override
  String get connFault => 'Veri yok / arıza';

  @override
  String get connBlocked => 'Görüş kapalı';

  @override
  String get connDegraded => 'Gürültülü';

  @override
  String get zoneKindBlindSpot => 'Kör nokta';

  @override
  String get zoneKindWarning => 'Uyarı bölgesi';

  @override
  String get zoneKindManeuver => 'Manevra alanı';

  @override
  String get dataQualitySample => 'Örnek ölçüler (doğrulanmamış)';

  @override
  String get dataQualityUserMeasured => 'Kullanıcı ölçümü';

  @override
  String get dataQualityVerified => 'Doğrulanmış veri';

  @override
  String get calibrationNotCalibrated => 'Kalibre edilmedi';

  @override
  String get calibrationEstimated => 'Tahmini';

  @override
  String get calibrationCalibrated => 'Kalibre edildi';

  @override
  String get onboardingWelcomeTitle => 'G-TECH\'e hoş geldiniz';

  @override
  String get onboardingWelcomeBody =>
      'Farklı araç türlerinin kör noktalarındaki nesneleri algılayan, risk seviyesini hesaplayan ve sürücüyü uyaran bir sistemin mobil prototipi.';

  @override
  String get onboardingSimTitle => 'Önce simülasyon';

  @override
  String get onboardingSimBody =>
      'Radar, LiDAR, ultrasonik, IMU ve GPS sensörleri yazılımla simüle edilir. Harici donanım veya internet gerekmez.';

  @override
  String get onboardingProfilesTitle => 'Her araç için tek uygulama';

  @override
  String get onboardingProfilesBody =>
      'Araç geometrisi, sensör konumları ve risk bölgeleri araç profilinden gelir. Profili değiştirdiğinizde radar ve risk bölgeleri de değişir.';

  @override
  String get onboardingSafetyTitle => 'Güvenlik uyarısı';

  @override
  String get onboardingAccept => 'Okudum, anladım';

  @override
  String get onboardingStart => 'Başla';

  @override
  String get dashActiveProfile => 'Etkin araç profili';

  @override
  String get dashMode => 'Çalışma modu';

  @override
  String get dashTargets => 'Algılanan hedef';

  @override
  String get dashSensors => 'Etkin sensör';

  @override
  String dashSensorsValue(String active, String total) {
    return '$active / $total';
  }

  @override
  String get dashRisk => 'Risk seviyesi';

  @override
  String get dashHealth => 'Sistem sağlığı';

  @override
  String get dashHealthOk => 'Sorun yok';

  @override
  String dashHealthIssues(String count) {
    return '$count sensörde sorun';
  }

  @override
  String get dashPerformance => 'İşlem performansı';

  @override
  String dashPerformanceValue(String hz, String ms) {
    return '$ms ms · $hz Hz';
  }

  @override
  String get dashSessionIdle => 'Oturum çalışmıyor';

  @override
  String get dashSessionRunning => 'Oturum çalışıyor';

  @override
  String get dashSessionPaused => 'Duraklatıldı';

  @override
  String get dashSessionFinished => 'Senaryo tamamlandı';

  @override
  String get dashOpenRadar => 'Radarı aç';

  @override
  String get dashQuickActions => 'Hızlı işlemler';

  @override
  String get dashTopRisks => 'Öne çıkan riskler';

  @override
  String get dashNoRisks => 'Şu an bildirilen risk yok.';

  @override
  String get dashEgoSpeed => 'Araç hızı';

  @override
  String get dashScenario => 'Senaryo';

  @override
  String get dashChangeProfile => 'Profili değiştir';

  @override
  String get radarLayers => 'Katmanlar';

  @override
  String get radarLayerZones => 'Risk bölgeleri';

  @override
  String get radarLayerCoverage => 'Sensör kapsama alanları';

  @override
  String get radarLayerRaw => 'Ham algılamalar';

  @override
  String get radarLayerPredictions => 'Tahmini hareket yolları';

  @override
  String get radarLayerTruth => 'Gerçek konumlar (yalnızca simülasyon)';

  @override
  String get radarLayerLanes => 'Yol ve şeritler';

  @override
  String get radarResetView => 'Görünümü sıfırla';

  @override
  String get radarZoomIn => 'Yakınlaştır';

  @override
  String get radarZoomOut => 'Uzaklaştır';

  @override
  String get radarNoSession => 'Radar verisi için bir oturum başlatın.';

  @override
  String radarTrackTitle(String id) {
    return 'Hedef #$id';
  }

  @override
  String get radarDistance => 'Mesafe';

  @override
  String get radarSpeed => 'Hız';

  @override
  String get radarRelativeSpeed => 'Yaklaşma hızı';

  @override
  String get radarHeading => 'Hareket yönü';

  @override
  String get radarTrackAge => 'Takip süresi';

  @override
  String get radarLastSeen => 'Son ölçüm';

  @override
  String get radarConfidence => 'Takip güveni';

  @override
  String get radarClassConfidence => 'Sınıf güveni';

  @override
  String get radarSensors => 'Katkı veren sensörler';

  @override
  String get radarTtc => 'Çarpışmaya kalan süre (TTC)';

  @override
  String get radarTtcNone => 'Çarpışma geometrisi yok';

  @override
  String get radarMinDistance => 'Tahmini en küçük mesafe';

  @override
  String get radarPositionStd => 'Konum belirsizliği';

  @override
  String get radarCoasting => 'Konum tahmine dayanıyor';

  @override
  String get radarBearingAmbiguous => 'Yön bilinmiyor (yalnızca mesafe ölçümü)';

  @override
  String radarScale(String meters) {
    return '$meters m';
  }

  @override
  String agoSeconds(String seconds) {
    return '$seconds s önce';
  }

  @override
  String get indicatorLeft => 'Sol sinyal';

  @override
  String get indicatorRight => 'Sağ sinyal';

  @override
  String get gearReverse => 'Geri vites';

  @override
  String get simScenario => 'Senaryo';

  @override
  String get simChooseScenario => 'Senaryo seç';

  @override
  String get simBuiltInScenarios => 'Hazır senaryolar';

  @override
  String get simCustomScenarios => 'Kendi senaryolarım';

  @override
  String get simSpeed => 'Simülasyon hızı';

  @override
  String simSpeedValue(String factor) {
    return '$factor×';
  }

  @override
  String get simTime => 'Senaryo zamanı';

  @override
  String simTimeValue(String time, String total) {
    return '$time / $total s';
  }

  @override
  String simSeed(String seed) {
    return 'Tohum: $seed';
  }

  @override
  String get simManualDrive => 'Elle sürüş';

  @override
  String get simManualDriveHint =>
      'Açıkken senaryodaki sürüş komutları yerine aşağıdaki değerler kullanılır.';

  @override
  String get simTargetSpeed => 'Hedef hız';

  @override
  String get simSteering => 'Direksiyon';

  @override
  String get simEditMode => 'Sahneyi düzenle';

  @override
  String get simEditHint =>
      'Nesneleri sürükleyerek taşıyın. Seçmek için dokunun.';

  @override
  String get simAddObject => 'Nesne ekle';

  @override
  String get simRemoveObject => 'Nesneyi kaldır';

  @override
  String get simObjectSpeed => 'Nesne hızı';

  @override
  String get simObjectHeading => 'Nesne yönü';

  @override
  String get simSaveScenario => 'Senaryo olarak kaydet';

  @override
  String get simScenarioName => 'Senaryo adı';

  @override
  String get simScenarioSaved => 'Senaryo kaydedildi';

  @override
  String get simEnvironment => 'Ortam koşulları';

  @override
  String get simLight => 'Işık';

  @override
  String get simRain => 'Yağmur';

  @override
  String get simFog => 'Sis';

  @override
  String get simEnvironmentNote =>
      'Ortam etkileri temsilîdir; gerçek sensör performansını göstermez.';

  @override
  String simUsesProfile(String name) {
    return 'Bu senaryo şu profille çalışır: $name';
  }

  @override
  String get simExpectHazard => 'Beklenti: tehlike uyarısı';

  @override
  String get simExpectNoHazard => 'Beklenti: tehlike uyarısı yok';

  @override
  String get simExpectFault => 'Beklenti: sensör arızası bildirimi';

  @override
  String get simFinished =>
      'Senaryo tamamlandı. Yeniden başlatmak için sıfırlayın.';

  @override
  String get simControls => 'Kontroller';

  @override
  String get vehBuiltIn => 'Hazır profil';

  @override
  String get vehCustom => 'Kullanıcı profili';

  @override
  String get vehSetActive => 'Etkin profil yap';

  @override
  String get vehIsActive => 'Etkin profil';

  @override
  String get vehNewProfile => 'Yeni profil';

  @override
  String get vehName => 'Profil adı';

  @override
  String get vehBrand => 'Marka';

  @override
  String get vehModel => 'Model';

  @override
  String get vehType => 'Araç türü';

  @override
  String get vehLength => 'Uzunluk';

  @override
  String get vehWidth => 'Genişlik';

  @override
  String get vehHeight => 'Yükseklik';

  @override
  String get vehWheelbase => 'Dingil mesafesi';

  @override
  String get vehFrontOverhang => 'Ön çıkıntı';

  @override
  String get vehRearOverhang => 'Arka çıkıntı';

  @override
  String get vehTurnRadius => 'Minimum dönüş yarıçapı';

  @override
  String get vehMaxSteer => 'En büyük direksiyon açısı';

  @override
  String get vehTrailer => 'Treyler';

  @override
  String get vehHasTrailer => 'Treyler bağlı';

  @override
  String get vehTrailerLength => 'Treyler uzunluğu';

  @override
  String get vehTrailerWidth => 'Treyler genişliği';

  @override
  String get vehKingpinToAxle => 'Mafsal–aks mesafesi';

  @override
  String vehSensorCount(String count) {
    return '$count sensör';
  }

  @override
  String vehZoneCount(String count) {
    return '$count risk bölgesi';
  }

  @override
  String vehDimensions(String length, String width) {
    return '$length × $width m';
  }

  @override
  String vehCopySuffix(String name) {
    return '$name (kopya)';
  }

  @override
  String get vehBuiltInReadOnly =>
      'Hazır profiller değiştirilemez. Düzenlemek için kopyalayın.';

  @override
  String get vehAutoZones => 'Risk bölgelerini ölçülerden otomatik türet';

  @override
  String get vehAutoSensors => 'Sensör yerleşimini ölçülerden otomatik türet';

  @override
  String get vehPreview => 'Önizleme';

  @override
  String get vehExportTitle => 'Profil JSON';

  @override
  String get vehImportTitle => 'Profil içe al';

  @override
  String get vehImportHint => 'Dışa aktarılmış profil JSON metnini yapıştırın.';

  @override
  String vehImportInvalid(String message) {
    return 'Geçerli bir profil değil: $message';
  }

  @override
  String get vehCannotDeleteActive => 'Etkin profil silinemez.';

  @override
  String get vehEditGeometry => 'Geometriyi düzenle';

  @override
  String get vehEditSensors => 'Sensörleri düzenle';

  @override
  String get errDimensionsMustBePositive => 'Ölçüler sıfırdan büyük olmalı.';

  @override
  String get errWheelbaseMustBePositive =>
      'Dingil mesafesi sıfırdan büyük olmalı.';

  @override
  String get errOverhangMustNotBeNegative => 'Çıkıntılar negatif olamaz.';

  @override
  String get errLengthMismatch =>
      'Uzunluk; dingil mesafesi, ön ve arka çıkıntının toplamına eşit olmalı.';

  @override
  String get errTurnRadiusTooSmall =>
      'Dönüş yarıçapı dingil mesafesinden küçük olamaz.';

  @override
  String get errTrailerDimensionsInvalid => 'Treyler ölçüleri geçersiz.';

  @override
  String get errNameRequired => 'Ad gerekli.';

  @override
  String get errInvalidNumber => 'Geçerli bir sayı girin.';

  @override
  String get sensPosition => 'Konum (x, y, z)';

  @override
  String get sensYaw => 'Montaj açısı';

  @override
  String get sensFov => 'Görüş açısı';

  @override
  String get sensRange => 'Menzil';

  @override
  String get sensMinRange => 'Minimum menzil';

  @override
  String get sensMaxRange => 'Maksimum menzil';

  @override
  String get sensRate => 'Ölçüm sıklığı';

  @override
  String get sensLatency => 'Gecikme';

  @override
  String get sensNoise => 'Ölçüm gürültüsü';

  @override
  String get sensMissProbability => 'Kaçırma olasılığı';

  @override
  String get sensFalseAlarm => 'Yanlış hedef oranı';

  @override
  String get sensBeams => 'Işın sayısı';

  @override
  String get sensSource => 'Veri kaynağı';

  @override
  String get sensLastData => 'Son veri';

  @override
  String get sensLoss => 'Veri kaybı';

  @override
  String get sensFrames => 'Alınan çerçeve';

  @override
  String get sensNever => 'hiç gelmedi';

  @override
  String get sensEnabled => 'Sensör etkin';

  @override
  String get sensNoneConfigured => 'Tanımlı sensör yok.';

  @override
  String get sensNoDataVsNoTarget =>
      '\"Veri yok\", sensörden hiç ölçüm gelmediği anlamına gelir. Sensör çalışıp hedef görmüyorsa durum \"Etkin\" kalır.';

  @override
  String get sensAdd => 'Sensör ekle';

  @override
  String get sensName => 'Sensör adı';

  @override
  String get sensId => 'Kimlik';

  @override
  String get sensCalibration => 'Kalibrasyon';

  @override
  String get alertEmpty => 'Henüz uyarı kaydı yok.';

  @override
  String get alertFilterAll => 'Tümü';

  @override
  String get alertFilterSimulated => 'Simülasyon';

  @override
  String get alertFilterReal => 'Gerçek';

  @override
  String get alertClearAll => 'Geçmişi temizle';

  @override
  String get alertClearConfirm => 'Bütün uyarı geçmişi silinecek.';

  @override
  String get alertChannels => 'Kanallar';

  @override
  String get channelVisual => 'Görsel';

  @override
  String get channelSound => 'Ses';

  @override
  String get channelVibration => 'Titreşim';

  @override
  String get channelSpeech => 'Konuşma';

  @override
  String get channelLog => 'Kayıt';

  @override
  String alertTtcValue(String seconds) {
    return 'TTC $seconds s';
  }

  @override
  String alertDistanceValue(String meters) {
    return '$meters m';
  }

  @override
  String get setAppearance => 'Görünüm';

  @override
  String get setTheme => 'Tema';

  @override
  String get setThemeSystem => 'Sistem';

  @override
  String get setThemeLight => 'Açık';

  @override
  String get setThemeDark => 'Koyu';

  @override
  String get setLanguage => 'Dil';

  @override
  String get setLanguageTr => 'Türkçe';

  @override
  String get setLanguageEn => 'English';

  @override
  String get setSpeedUnit => 'Hız birimi';

  @override
  String get setAlerts => 'Uyarılar';

  @override
  String get setSound => 'Sesli uyarı';

  @override
  String get setVibration => 'Titreşim';

  @override
  String get setSpeech => 'Konuşmalı uyarı';

  @override
  String get setMinLevel => 'En düşük uyarı seviyesi';

  @override
  String get setMinLevelHint =>
      'Bu seviyenin altındaki riskler yalnızca ekranda gösterilir.';

  @override
  String get setTestAlert => 'Uyarıyı dene';

  @override
  String get setRisk => 'Risk eşikleri';

  @override
  String get setRiskNote =>
      'Eşikler deneyseldir; saha verisiyle doğrulanmamıştır ve bir düzenlemeye uygunluk iddiası taşımaz.';

  @override
  String get setTtcCritical => 'Kritik TTC eşiği';

  @override
  String get setTtcHigh => 'Yüksek risk TTC eşiği';

  @override
  String get setTtcMedium => 'Orta risk TTC eşiği';

  @override
  String get setHighDistance => 'Yakın geçiş mesafesi';

  @override
  String get setProximity => 'Yakınlık mesafesi';

  @override
  String get setRestoreDefaults => 'Varsayılanlara dön';

  @override
  String get setPerformance => 'Performans';

  @override
  String get setPerformanceMode => 'Performans modu';

  @override
  String get setPerformanceModeHint =>
      'Düşük donanımlı telefonlar için işlem sıklığını ve çizim ayrıntısını azaltır.';

  @override
  String get setData => 'Veri ve gizlilik';

  @override
  String get setRecordSessions => 'Oturumları kaydet';

  @override
  String get setRecordSessionsHint =>
      'Sensör verileri yeniden oynatma için saklanır. Kamera görüntüleri kaydedilmez.';

  @override
  String get setRetention => 'Kayıt saklama süresi';

  @override
  String setRetentionDays(String days) {
    return '$days gün';
  }

  @override
  String get setRetentionForever => 'Süresiz';

  @override
  String get setStorageUsed => 'Veri tabanı boyutu';

  @override
  String get setClearHistory => 'Bütün geçmiş kayıtları sil';

  @override
  String get setClearHistoryConfirm =>
      'Uyarılar, oturumlar, kayıtlar ve test sonuçları silinecek. Profiller ve ayarlar korunur.';

  @override
  String get setPrivacyNote =>
      'Kamera görüntüsü ve konum verisi cihazdan çıkmaz. Uygulama hesap, bulut veya sunucu kullanmaz.';

  @override
  String get setShowOnboarding => 'İlk kurulum ekranını yeniden göster';

  @override
  String get modeChoose => 'Çalışma modunu seç';

  @override
  String get modeReplayHint => 'Kayıt, Raporlar ekranından seçilir.';

  @override
  String get modeReplayNote =>
      'Kaydedilmiş bir oturumun sensör verileri yeniden işleniyor. Sonuçlar o kayıttaki verinin türünü (gerçek / sentetik) taşır; oynatmadaki uyarılar geçmişe yeniden yazılmaz.';

  @override
  String get replayTag => 'KAYIT';

  @override
  String get repRecordHint =>
      'Açıkken her oturumun sensör verileri yeniden oynatma için saklanır. Kamera görüntüleri kaydedilmez.';

  @override
  String get repNoSessions => 'Henüz kayıtlı oturum yok.';

  @override
  String get repSummaryOnly => 'Yalnızca özet (çerçeve kaydı yok)';

  @override
  String get repRecorded => 'Kayıtlı';

  @override
  String get repDuration => 'Süre';

  @override
  String get repFrames => 'Çerçeve';

  @override
  String get repAlerts => 'Uyarı';

  @override
  String get repMaxLevel => 'En yüksek seviye';

  @override
  String get repPlay => 'Oynat';

  @override
  String get repExportJson => 'JSON dışa aktar';

  @override
  String get repExportFramesCsv => 'Çerçeveleri CSV dışa aktar';

  @override
  String get repExportAlertsCsv => 'Uyarıları CSV dışa aktar';

  @override
  String get repExportAllSessions => 'Oturum özetlerini CSV dışa aktar';

  @override
  String get repExportAllAlerts => 'Bütün uyarıları CSV dışa aktar';

  @override
  String repExported(String name, String size) {
    return '$name hazırlandı ($size)';
  }

  @override
  String repExportFailed(String error) {
    return 'Dışa aktarılamadı: $error';
  }

  @override
  String get repExportNote =>
      'Dosya, yalnızca sizin seçtiğiniz uygulamayla paylaşılır. Uygulama kendiliğinden hiçbir yere veri göndermez.';

  @override
  String get repDeleteConfirm =>
      'Bu oturum ve kayıtlı sensör verileri silinsin mi?';

  @override
  String get repNoFrames => 'Bu oturumda oynatılacak çerçeve yok.';

  @override
  String repReplaying(String name) {
    return 'Oynatılıyor: $name';
  }

  @override
  String repReplayProgress(String time, String total) {
    return '$time / $total s';
  }

  @override
  String get repExitReplay => 'Oynatmadan çık';

  @override
  String get repOpenRadar => 'Radarda izle';

  @override
  String get repReplayFinished => 'Kayıt sonuna gelindi.';

  @override
  String repSessionOf(String date, String mode) {
    return '$mode · $date';
  }

  @override
  String get modePhoneNote =>
      'Bu modda araçta mesafe ölçen bir sensör yoktur. Telefon kendi hareketini ölçer; kamera açıksa nesneleri de algılar ama mesafeyi yalnızca tahmin eder. Bu yüzden bölgeler \"Veri yetersiz\" olarak bildirilir.';

  @override
  String get anNoSession => 'Veri için bir oturum başlatın.';

  @override
  String get anSinceStart => 'Oturum başından beri';

  @override
  String get anFramesProcessed => 'İşlenen sensör çerçevesi';

  @override
  String get anFramesDroppedStale => 'Atılan çerçeve (çok eski)';

  @override
  String get anFramesDroppedUnknown => 'Atılan çerçeve (tanımsız sensör)';

  @override
  String get anDetections => 'Takibe verilen algılama';

  @override
  String get anOutliers => 'Atılan ölçüm (geçersiz / aykırı)';

  @override
  String get anSelfDetections => 'Atılan ölçüm (aracın kendi gövdesi)';

  @override
  String get anBySensor => 'Sensör başına katkı';

  @override
  String anDetectionCount(String count) {
    return '$count algılama';
  }

  @override
  String get anEgoEstimate => 'Araç hareket kestirimi';

  @override
  String get anEgoFromSensors => 'Sensörlerden kestirildi';

  @override
  String get anYawRate => 'Sapma hızı';

  @override
  String get anManeuver => 'Manevra';

  @override
  String get anConfidence => 'Güven';

  @override
  String get anTracks => 'Takipler';

  @override
  String anTracksSummary(String coasting, String confirmed, String tentative) {
    return '$confirmed doğrulanmış · $tentative aday · $coasting tahminle sürüyor';
  }

  @override
  String get anFusionNote =>
      'Her sensör yalnızca gerçekten ölçtüğü büyüklüğe katkı verir: radar konum ve radyal hız, LiDAR ve ultrasonik konum, kamera sınıf ve yön. Gerçek ve sentetik ölçümler aynı takipte birleştirilmez.';

  @override
  String get anNoTracks => 'Şu an takip edilen hedef yok.';

  @override
  String get anConfirmed => 'Doğrulandı';

  @override
  String get anTentative => 'Aday';

  @override
  String get anPosition => 'Konum (x ileri, y sol)';

  @override
  String get anVelocity => 'Hız (yere göre)';

  @override
  String get anRelVelocity => 'Bağıl hız (araca göre)';

  @override
  String get anVelocityStd => 'Hız belirsizliği';

  @override
  String get anHits => 'Ölçüm sayısı';

  @override
  String anXY(String x, String y) {
    return 'x $x · y $y';
  }

  @override
  String anMpsXY(String x, String y) {
    return 'x $x · y $y m/s';
  }

  @override
  String get anBySide => 'Taraflara göre';

  @override
  String get anAssessments => 'Değerlendirmeler';

  @override
  String get anNoAssessments => 'Şu an değerlendirme yok.';

  @override
  String get anZoneLevel => 'Bölge düzeyi';

  @override
  String get anCurrentDistance => 'Şu anki mesafe (gövdeler arası)';

  @override
  String get anClosingSpeed => 'Yaklaşma hızı';

  @override
  String get anTimeOfMinDistance => 'En yakın ana kalan süre';

  @override
  String get anZones => 'Bölgeler';

  @override
  String get anRiskNote =>
      'Risk eşikleri deneyseldir ve saha verisiyle doğrulanmamıştır. Risk motoru simülasyonun gerçek durumunu görmez; yalnızca sensör verisinden türetilen takipleri kullanır.';

  @override
  String get camPrivacy =>
      'Görüntü yalnızca bu cihazda, bellekte işlenir. Kaydedilmez ve hiçbir yere gönderilmez. Ses kaydı yapılmaz.';

  @override
  String get camModeRequired =>
      'Kamera yalnızca \"Telefon sensörleri\" ve \"Hibrit\" modunda kullanılır.';

  @override
  String get camUseInSession => 'Kamerayla nesne algıla';

  @override
  String get camUseInSessionDesc =>
      'Kamera izni oturum başlatılınca istenir. Oturum duraklatılınca kamera kapanır.';

  @override
  String get camStartHint => 'Kamerayı açmak için oturumu başlatın.';

  @override
  String get camOpening => 'Kamera açılıyor…';

  @override
  String get camAccessDenied =>
      'Kamera izni verilmedi. Kamera kullanılmıyor; uygulamanın geri kalanı çalışmaya devam eder.';

  @override
  String get camAccessUnavailable => 'Kamera veya model kullanılamıyor.';

  @override
  String get camModel => 'Model';

  @override
  String get camFps => 'Çıkarım hızı';

  @override
  String camFpsValue(String fps) {
    return '$fps kare/s';
  }

  @override
  String get camLatency => 'Kare başına gecikme';

  @override
  String camMsValue(String ms) {
    return '$ms ms';
  }

  @override
  String get camFrames => 'İşlenen kare';

  @override
  String get camError => 'Son hata';

  @override
  String get camDetections => 'Algılanan nesneler';

  @override
  String get camNoDetections => 'Son karede ilgili nesne algılanmadı.';

  @override
  String get camThreshold => 'En düşük güven puanı';

  @override
  String get camBearing => 'Yön';

  @override
  String camRangeEstimate(String meters) {
    return '≈ $meters m (tahmin)';
  }

  @override
  String get camNoRangeEstimate => 'mesafe tahmini yok';

  @override
  String get camAssumptionNote =>
      'Kameranın araçtaki konumu (arkada, ortada, geriye bakıyor) ve görüş açısı varsayımdır; kalibre edilmemiştir. Mesafe, nesnenin tipik boyundan hesaplanan kaba bir tahmindir; ölçüm değildir. Model sonuçlarının doğruluğu bu uygulamada ölçülmemiştir.';

  @override
  String get camHybridNote =>
      'Hibrit modda kamera algılamaları yalnızca bu ekranda gösterilir; sanal sensörlerin takipleriyle birleştirilmez.';

  @override
  String get modeHybridNote =>
      'Simülasyon değişmeden çalışır. Telefonun gerçek sensörleri ayrıca okunur ve GERÇEK etiketiyle gösterilir; sanal aracın hareketine karıştırılmaz.';

  @override
  String get modeNoSimulation =>
      'Bu modda simülasyon kullanılmıyor. Senaryo ve sahne kontrolleri kapalı.';

  @override
  String get phoneLiveTitle => 'Telefon sensörleri (canlı)';

  @override
  String get phoneAccel => 'İvmeölçer (cihaz eksenleri)';

  @override
  String get phoneGyro => 'Jiroskop (cihaz eksenleri)';

  @override
  String get phoneYawRate => 'Sapma hızı (düşey eksen)';

  @override
  String get phoneGpsSpeed => 'GPS hızı';

  @override
  String get phoneGpsAccuracy => 'Konum doğruluğu';

  @override
  String get phoneLocation => 'Konum erişimi';

  @override
  String get phoneLocationGranted => 'İzin verildi';

  @override
  String get phoneLocationDenied => 'İzin yok — GPS kullanılmıyor';

  @override
  String get phoneLocationServiceOff => 'Konum servisi kapalı';

  @override
  String get phoneLocationNotAsked => 'Oturum başlatılınca sorulacak';

  @override
  String get phoneMountNote =>
      'Telefonun ileri yönü kalibre edilmedi; ivme ve jiroskop değerleri cihaz eksenlerindedir. Kalibrasyon merkezinden ölçülebilir.';

  @override
  String vec3Value(String x, String y, String z) {
    return 'x $x · y $y · z $z';
  }

  @override
  String radPerSec(String value) {
    return '$value rad/s';
  }

  @override
  String get aboutProject => 'Proje';

  @override
  String get aboutProjectBody =>
      'G-TECH, tüm araç türlerine uyarlanabilir akıllı kör nokta algılama ve risk uyarı sistemidir. Her araç için ayrı uygulama yerine ortak bir yazılım çekirdeği ve dinamik araç profilleri kullanır.';

  @override
  String get aboutTeam => 'Ekip';

  @override
  String get aboutVersion => 'Sürüm';

  @override
  String get aboutPrinciples => 'Geliştirme ilkeleri';

  @override
  String get aboutLicenses => 'Açık kaynak lisansları';

  @override
  String get aboutLimitations => 'Sınırlamalar';

  @override
  String get aboutLimitationsBody =>
      'Fren, gaz veya direksiyona müdahale etmez. Tek bir telefon kamerası bütün kör noktaları göremez. Monoküler görüntüden mesafe yalnızca tahmin edilir. Simülasyon sonuçları gerçek dünya performansını temsil etmez. UNECE R151/R159 gibi düzenlemelere uygunluk doğrulanmamıştır.';

  @override
  String get tstNote =>
      'Senaryolar arayüzsüz koşulur; ölçütler simülasyonun referans (gerçek durum) verisine karşı hesaplanır. Sonuçlar sentetik veriye aittir ve gerçek dünya başarımını göstermez. Koşular ayarlardaki güncel (deneysel) risk eşikleriyle yapılır.';

  @override
  String get tstRunAll => 'Tümünü koş';

  @override
  String get tstRunOne => 'Senaryoyu koş';

  @override
  String tstProgress(String done, String name, String total) {
    return '$done / $total · $name';
  }

  @override
  String get tstProfileOwn => 'Senaryonun aracı';

  @override
  String get tstProfileActive => 'Etkin profil';

  @override
  String get tstPassed => 'Geçti';

  @override
  String get tstFailed => 'Kaldı';

  @override
  String get tstNoExpectation => 'Beklenti yok';

  @override
  String get tstNotRun => 'Henüz koşulmadı';

  @override
  String tstRunError(String error) {
    return 'Koşulamadı: $error';
  }

  @override
  String tstBatchDone(String count) {
    return '$count senaryo koşuldu';
  }

  @override
  String get tstLastRun => 'Son koşu';

  @override
  String get tstProfile => 'Araç profili';

  @override
  String get tstPrecision => 'Kesinlik';

  @override
  String get tstRecall => 'Duyarlılık';

  @override
  String get tstF1 => 'F1';

  @override
  String get tstCounts => 'Doğru / yanlış / kaçan';

  @override
  String get tstPositionMae => 'Konum hatası (ortalama)';

  @override
  String get tstVelocityMae => 'Hız hatası (ortalama)';

  @override
  String get tstFirstHazard => 'İlk tehlike uyarısı';

  @override
  String get tstReferenceHazard => 'Referans tehlike anı';

  @override
  String get tstAlertDelay => 'Uyarı gecikmesi';

  @override
  String get tstFalseAlarm => 'Yanlış alarm oranı';

  @override
  String get tstIdSwitches => 'Kimlik değişimi';

  @override
  String get tstMaxLevels => 'En yüksek seviyeler';

  @override
  String get tstCompute => 'İşlem süresi';

  @override
  String get tstSeed => 'Tohum';

  @override
  String get tstFailExpectedHazard => 'Beklenen tehlike uyarısı verilmedi';

  @override
  String get tstFailUnexpectedHazard => 'Beklenmeyen tehlike uyarısı verildi';

  @override
  String get tstFailExpectedSide => 'Beklenen tarafta uyarı verilmedi';

  @override
  String get tstFailExpectedFault => 'Beklenen sensör arızası bildirilmedi';

  @override
  String get tstExportCsv => 'Sonuçları CSV dışa aktar';

  @override
  String get tstExportJson => 'Sonuçları JSON dışa aktar';

  @override
  String get tstClear => 'Test sonuçlarını sil';

  @override
  String get tstClearConfirm => 'Saklanan bütün test sonuçları silinecek.';

  @override
  String get statTestsTitle => 'Senaryo testleri';

  @override
  String get statNoTests =>
      'Henüz test koşulmadı. Ölçütler yalnızca test merkezinde koşulan senaryolardan hesaplanır.';

  @override
  String get statOpenTests => 'Test merkezini aç';

  @override
  String statLatestNote(String cases, String runs) {
    return 'Sayılar, her senaryo ve araç çifti için en yeni koşudan hesaplanır ($cases durum; saklanan toplam $runs koşu).';
  }

  @override
  String get statMeanPositionMae => 'Ortalama konum hatası';

  @override
  String get statMeanVelocityMae => 'Ortalama hız hatası';

  @override
  String get statMeanDelay => 'Ortalama uyarı gecikmesi';

  @override
  String get statMeanFalseAlarm => 'Ortalama yanlış alarm oranı';

  @override
  String get statPerScenario => 'Senaryo başına kesinlik ve duyarlılık';

  @override
  String get statAlertsTitle => 'Uyarı geçmişi';

  @override
  String get statLevel => 'Seviye';

  @override
  String get statTotal => 'Toplam';

  @override
  String get statNoAlerts => 'Uyarı kaydı yok.';

  @override
  String get statSessionsTitle => 'Oturumlar';

  @override
  String get statSessionCount => 'Oturum sayısı';

  @override
  String get statTotalDuration => 'Toplam süre';

  @override
  String get statRealOrHybrid => 'Gerçek / hibrit';

  @override
  String get statSimulation => 'Simülasyon';

  @override
  String get statRealTitle => 'Gerçek veri doğruluğu';

  @override
  String get statRealNote =>
      'Gerçek sensör verisi için doğrulanmış referans bulunmadığından kesinlik, duyarlılık veya başarı oranı hesaplanmaz. Bu ekrandaki gerçek veri sayıları yalnızca kayıt sayımıdır.';

  @override
  String get hlthDatabase => 'Veri tabanı';

  @override
  String get hlthDbOk => 'Çalışıyor';

  @override
  String get hlthDbMemory =>
      'Açılamadı — veriler yalnızca bellekte tutuluyor ve uygulama kapanınca kaybolur';

  @override
  String get hlthState => 'Durum';

  @override
  String get hlthLoop => 'Algılama döngüsü';

  @override
  String get hlthTickRate => 'Döngü hızı';

  @override
  String get hlthPipelineTime => 'Hat işlem süresi (son döngü)';

  @override
  String get hlthSessionTime => 'Oturum zamanı';

  @override
  String get hlthSensors => 'Sensörler';

  @override
  String get hlthSensorTotal => 'Tanımlı sensör';

  @override
  String get hlthSensorActive => 'Etkin';

  @override
  String get hlthSensorStale => 'Verisi gecikmiş';

  @override
  String get hlthSensorFault => 'Arızalı';

  @override
  String get hlthSensorOther => 'Kapalı veya bağlanıyor';

  @override
  String get hlthNoSession =>
      'Oturum henüz ilerlemedi; sensör durumu bilinmiyor.';

  @override
  String hlthFaultList(String list) {
    return 'Arızalı: $list';
  }

  @override
  String get hlthRecords => 'Saklanan kayıtlar';

  @override
  String get hlthAlertCount => 'Uyarı';

  @override
  String get hlthSessionCount => 'Oturum';

  @override
  String get hlthFrameCount => 'Sensör çerçevesi';

  @override
  String get hlthTestCount => 'Test sonucu';

  @override
  String get hlthLogs => 'Olay günlüğü';

  @override
  String get hlthNoLogs => 'Günlük kaydı yok.';

  @override
  String get hlthClearLogs => 'Günlüğü temizle';

  @override
  String get hlthRefresh => 'Yenile';

  @override
  String get layNote =>
      'Sensörü çizimde sürükleyerek taşıyın veya aşağıdaki denetimlerle düzenleyin. Çizimde +X (ileri) yukarı, +Y (sol) soldadır.';

  @override
  String get layBuiltIn =>
      'Hazır profillerin yerleşimi değiştirilemez. Düzenlemek için bir kopya oluşturun.';

  @override
  String get layMakeCopy => 'Düzenlenebilir kopya oluştur';

  @override
  String get layAdd => 'Sensör ekle';

  @override
  String get layResetAuto => 'Otomatik yerleşime dön';

  @override
  String get layResetConfirm =>
      'Elle yapılan bütün yerleşim değişiklikleri silinecek ve sensörler araç ölçülerinden yeniden türetilecek.';

  @override
  String get layAuto => 'Yerleşim araç ölçülerinden otomatik türetiliyor';

  @override
  String get layManual => 'Yerleşim elle düzenlendi';

  @override
  String get layUnsaved => 'Kaydedilmemiş değişiklik var';

  @override
  String get layNoSelection => 'Düzenlemek için bir sensör seçin.';

  @override
  String get layName => 'Ad';

  @override
  String get layPosX => 'Boyuna konum (X, ileri +)';

  @override
  String get layPosY => 'Yanal konum (Y, sol +)';

  @override
  String get layHeight => 'Yerden yükseklik';

  @override
  String get layYaw => 'Bakış yönü (0° ileri, sola +)';

  @override
  String get layFov => 'Görüş açısı';

  @override
  String get layMaxRange => 'En büyük menzil';

  @override
  String get layEnabled => 'Etkin';

  @override
  String layNewName(String n, String type) {
    return '$type $n';
  }

  @override
  String get layCoverage => 'Bölge kapsaması';

  @override
  String get layCoverageNote =>
      'Yalnızca geometrik hesaptır: sensörün konumu, yönü, görüş açısı ve menzili kullanılır. Gövdenin veya treylerin görüşü kapatması ve gerçek algılama başarımı dahil değildir.';

  @override
  String layZoneLabel(String kind, String side) {
    return '$kind · $side';
  }

  @override
  String layErrDuplicate(String name) {
    return '$name: sensör kimliği yineleniyor';
  }

  @override
  String get layErrName => 'Adı boş olan sensör var';

  @override
  String layErrNumber(String name) {
    return '$name: geçersiz sayı';
  }

  @override
  String layErrOutside(String name) {
    return '$name: araç gövdesinin dışında';
  }

  @override
  String layErrHeight(String name) {
    return '$name: yükseklik araç yüksekliğini aşıyor';
  }

  @override
  String layErrFov(String name) {
    return '$name: görüş açısı 0–360° aralığında olmalı';
  }

  @override
  String layErrRange(String name) {
    return '$name: menzil değerleri tutarsız';
  }

  @override
  String layErrRate(String name) {
    return '$name: ölçüm sıklığı sıfırdan büyük olmalı';
  }

  @override
  String get calNote =>
      'Kalibrasyon değerleri yalnızca bu adımlar yapıldığında dolar; yapılmayan değer \"kalibre edilmedi\" olarak kalır. Yordamlar gerçek bir araçta doğrulanmamıştır.';

  @override
  String get calMountTitle => 'Telefon montajı';

  @override
  String get calStationary => 'Dururken kalibre et';

  @override
  String get calStationaryHint =>
      'Araç dururken ve telefon tutucusunda sabitken başlatın. 3 saniye boyunca telefona dokunmayın. Eğim ve jiroskop sapması ölçülür.';

  @override
  String get calForward => 'İleri yönü öğren';

  @override
  String get calForwardHint =>
      'Bir yolcu, araç düz bir hatta sabit biçimde hızlanırken başlatsın. 3 saniyelik ortalama ivmenin yönü \"ileri\" kabul edilir. Sürücü sürüş sırasında telefonu kullanmamalıdır.';

  @override
  String get calCapturing => 'Ölçülüyor…';

  @override
  String get calStatus => 'Durum';

  @override
  String get calTilt => 'Ekranın düşeyle açısı';

  @override
  String get calRoll => 'Yana yatış';

  @override
  String get calGravity => 'Ölçülen yer çekimi';

  @override
  String get calGyroBias => 'Jiroskop sapması';

  @override
  String get calForwardState => 'İleri yön';

  @override
  String get calForwardKnown => 'Ölçüldü';

  @override
  String get calForwardUnknown => 'Ölçülmedi — boyuna / yanal ivme hesaplanmaz';

  @override
  String get calMeasuredAt => 'Ölçüm zamanı';

  @override
  String calDegPerSec(String value) {
    return '$value °/s';
  }

  @override
  String calAccelValue(String value) {
    return '$value m/s²';
  }

  @override
  String get calResetMount => 'Montaj kalibrasyonunu sil';

  @override
  String get calFailNoSamples =>
      'Yeterli sensör verisi gelmedi. Cihazda ivmeölçer ve jiroskop olmalı.';

  @override
  String get calFailMoving =>
      'Telefon ölçüm sırasında hareket etti. Sabitleyip yeniden deneyin.';

  @override
  String get calFailGravity =>
      'Ölçülen yer çekimi beklenen aralıkta değil; ivmeölçer güvenilir görünmüyor.';

  @override
  String get calFailWeak =>
      'Yatay ivme çok zayıf. Araç belirgin biçimde hızlanırken deneyin.';

  @override
  String get calDone => 'Kalibrasyon kaydedildi';

  @override
  String get calCameraTitle => 'Kamera konumu';

  @override
  String get calCameraHint =>
      'Telefon kamerasının araç üzerindeki yerini ölçerek girin. Girilmezse varsayım kullanılır: aracın arkasında, ortada, geriye bakıyor.';

  @override
  String get calAssumed => 'VARSAYIM';

  @override
  String get calUserEntered => 'KULLANICI GİRDİ';

  @override
  String get calCameraFov => 'Yatay görüş açısı';

  @override
  String get calCameraSave => 'Kamera konumunu kaydet';

  @override
  String get calCameraReset => 'Varsayıma dön';

  @override
  String get phoneLongAccel => 'Boyuna ivme (ileri +)';

  @override
  String get phoneLatAccel => 'Yanal ivme (sol +)';

  @override
  String get phoneNeedsForward => 'ileri yön kalibre edilmedi';

  @override
  String get mntDisclaimer =>
      'Bu öneriler araç profilindeki ölçülerden türetilen ÖRNEK yerleşimdir. Belirli bir araç veya ürün için doğrulanmış montaj talimatı değildir; gerçek sensörlerin başarımı ve yasal uygunluk sınanmamıştır. Montaj, aracın ve sensörün üretici talimatlarına göre yetkin bir kişi tarafından yapılmalıdır.';

  @override
  String mntFor(String name, String type) {
    return '$name · $type';
  }

  @override
  String get mntLayoutTitle => 'Önerilen yerleşim';

  @override
  String get mntOpenEditor => 'Yerleşim düzenleyicisini aç';

  @override
  String get mntSensorsTitle => 'Sensör başına montaj';

  @override
  String get mntPosition => 'Konum';

  @override
  String mntFromRear(String d) {
    return 'arka uçtan $d m ileride';
  }

  @override
  String mntBehindRear(String d) {
    return 'arka ucun $d m gerisinde';
  }

  @override
  String mntFromFront(String d) {
    return 'ön uçtan $d m geride';
  }

  @override
  String mntAheadFront(String d) {
    return 'ön ucun $d m ilerisinde';
  }

  @override
  String get mntAtRearEnd => 'arka uçta';

  @override
  String get mntAtFrontEnd => 'ön uçta';

  @override
  String get mntLateral => 'Yanal';

  @override
  String get mntCenter => 'orta eksende';

  @override
  String mntLeftOfCenter(String d) {
    return 'orta eksenin $d m solunda';
  }

  @override
  String mntRightOfCenter(String d) {
    return 'orta eksenin $d m sağında';
  }

  @override
  String mntOutside(String d) {
    return 'gövde kenarının $d m dışında (ayna veya braket)';
  }

  @override
  String get mntHeight => 'Yerden yükseklik';

  @override
  String get mntFacing => 'Bakış yönü';

  @override
  String mntFacingValue(String deg, String dir) {
    return '$dir ($deg°)';
  }

  @override
  String get mntDirForward => 'ileri';

  @override
  String get mntDirForwardLeft => 'sol ileri';

  @override
  String get mntDirLeft => 'sola';

  @override
  String get mntDirRearLeft => 'sol geri';

  @override
  String get mntDirRear => 'geri';

  @override
  String get mntDirRearRight => 'sağ geri';

  @override
  String get mntDirRight => 'sağa';

  @override
  String get mntDirForwardRight => 'sağ ileri';

  @override
  String get mntFovRange => 'Görüş açısı / menzil';

  @override
  String mntFovRangeValue(String fov, String range) {
    return '$fov° / $range m';
  }

  @override
  String get mntCovers => 'Gördüğü bölgeler';

  @override
  String get mntCoversNone =>
      'tek başına hiçbir bölgeyi anlamlı ölçüde görmüyor';

  @override
  String mntZoneRatio(String percent, String zone) {
    return '$zone $percent';
  }

  @override
  String get mntCoverageTitle => 'Önerilen yerleşimin bölge kapsaması';

  @override
  String get mntTypeTitle => 'Sensör türüne göre genel yönergeler';

  @override
  String get mntRadarTips =>
      'Radarın önünde metal parça, plaka veya metalik boya katmanı olmamalıdır; plastik tampon arkasına takılabilir. Sensör ekseni yere paralel olmalı, titreşmeyecek biçimde sabitlenmelidir. Aynı frekanstaki iki radar birbirine doğru bakmamalıdır.';

  @override
  String get mntUltrasonicTips =>
      'Ultrasonik sensörün yüzeyi açıkta kalmalı; çamur, kar ve boya ölçümü bozar. Yere çok yakın montaj zemini engel gibi gösterebilir. Komşu sensörler birbirinin yankısını almayacak aralıkta olmalıdır.';

  @override
  String get mntLidarTips =>
      'LiDAR\'ın görüş alanında gövde parçası olmamalı; pencere temiz tutulmalıdır. Yağmur, sis ve toz menzili düşürür. Göz güvenliği sınıfı ve montaj yüksekliği üretici belgesinden doğrulanmalıdır.';

  @override
  String get mntCameraTips =>
      'Kamera merceği temiz olmalı, güneşe doğrudan bakmamalı ve titreşmemelidir. Kamera yön ve sınıf verir; mesafeyi ölçmez. Gece ve ters ışıkta başarım düşer. Görüntü kaydı veya paylaşımı ilgili gizlilik kurallarına tabidir.';

  @override
  String get mntPhoneTitle => 'Telefonun yerleştirilmesi';

  @override
  String get mntPhoneTips =>
      'Telefon sağlam bir tutucuya, sürücünün yol görüşünü ve hava yastığı açılma alanlarını kapatmayacak biçimde takılmalıdır. Tutucu takıldıktan sonra kalibrasyon merkezinde durağan ölçüm yapılmalı; telefon yerinden oynarsa yinelenmelidir. Tek bir telefon kamerası yalnızca baktığı yönü görür; bütün kör noktaları kapsayamaz. Sürücü sürüş sırasında telefonu kullanmamalıdır.';

  @override
  String get mntSafetyTitle => 'Güvenlik ve sınırlar';

  @override
  String get mntSafety1 =>
      'Bu uygulama fren, gaz veya direksiyona müdahale etmez; uyarıları sürücünün aynaları ve doğrudan bakışıyla yaptığı denetimin yerini tutmaz.';

  @override
  String get mntSafety2 =>
      'Aracın elektrik sistemine yapılan bağlantılar sigortalı olmalı ve aracın kendi güvenlik sistemlerinin kablolarına dokunulmamalıdır.';

  @override
  String get mntSafety3 =>
      'Gövdeye delik açmak veya parça eklemek aracın garantisini, muayene uygunluğunu ve sigortasını etkileyebilir; önce ilgili kurallar öğrenilmelidir.';

  @override
  String get mntSafety4 =>
      'Harici sensör donanımı (DENEYAP / ESP32) bağlantısı bu sürümde yalnızca yazılım arayüzü ve sahte (yazılımsal) düğüm olarak vardır; gerçek donanımla denenmemiştir.';

  @override
  String get titleHardware => 'Harici donanım';

  @override
  String get hwDisclaimer =>
      'Bu sürümde gerçek bir donanım bağlantısı YOKTUR. DENEYAP Kart / ESP32 için satır protokolü ve yazılım arayüzü hazırdır; BLE, Wi-Fi veya USB taşıma katmanı yazılmamış ve hiçbir gerçek kartla denenmemiştir.';

  @override
  String get hwMockTag => 'SAHTE DONANIM';

  @override
  String get hwMockSwitch => 'Sahte donanım düğümü';

  @override
  String get hwMockSwitchHint =>
      'Simülasyon çerçeveleri satır protokolünden geçirilerek alınır. Veri sentetik kalır.';

  @override
  String get hwFaultSwitch => 'Hat hatası üret';

  @override
  String get hwFaultSwitchHint =>
      'Satırların yaklaşık %5\'i kasıtlı olarak bozulur, kaybolur veya yinelenir.';

  @override
  String get hwNeedsSim =>
      'Sahte düğüm yalnızca simülasyon kullanan modlarda (tam simülasyon, hibrit) çalışır.';

  @override
  String get hwStatus => 'Bağlantı durumu';

  @override
  String get hwNotActive => 'Harici donanım bağlantısı kullanılmıyor.';

  @override
  String get hwConnected => 'Bağlı';

  @override
  String get hwDisconnected => 'Bağlı değil';

  @override
  String get hwWaitingHello => 'El sıkışma bekleniyor';

  @override
  String get hwTransport => 'Taşıma';

  @override
  String get hwNode => 'Düğüm';

  @override
  String get hwFirmware => 'Yazılım sürümü';

  @override
  String get hwProtocol => 'Protokol';

  @override
  String get hwClockOffset => 'Saat kayması';

  @override
  String get hwAnnounced => 'Bildirilen sensör';

  @override
  String get hwLines => 'Alınan satır';

  @override
  String get hwAccepted => 'Kabul edilen çerçeve';

  @override
  String get hwRejected => 'Reddedilen satır';

  @override
  String get hwLost => 'Kayıp çerçeve (sıra boşluğu)';

  @override
  String get hwLastError => 'Son hata';

  @override
  String get hwNoError => 'Yok';

  @override
  String get hwRejectReasons => 'Ret nedenleri';

  @override
  String get hwErrMalformed => 'Biçim hatalı';

  @override
  String get hwErrTooLong => 'Satır çok uzun';

  @override
  String get hwErrChecksum => 'Sağlama toplamı tutmuyor';

  @override
  String get hwErrVersion => 'Protokol sürümü desteklenmiyor';

  @override
  String get hwErrType => 'Bilinmeyen satır türü';

  @override
  String get hwErrPayload => 'İçerik bozuk veya eksik';

  @override
  String get hwErrNoHandshake => 'El sıkışmadan önce çerçeve';

  @override
  String get hwErrUnknownSensor => 'Profilde olmayan sensör';

  @override
  String get hwErrTypeMismatch => 'Sensör türü uyuşmuyor';

  @override
  String get hwErrOutOfOrder => 'Sıra dışı veya yinelenen';

  @override
  String get hwErrTimestamp => 'Zaman damgası geçersiz';

  @override
  String get hwProtocolTitle => 'Protokol özeti';

  @override
  String get hwProtocolBody =>
      'Her satır: \$GT1,<tür>,<JSON>*HH. Tür H el sıkışma, F sensör çerçevesidir. HH, \$ ile * arasındaki baytların XOR sağlama toplamıdır. Birimler SI\'dır. Sensör konumları karttan gelmez; araç profilindeki yerleşim kullanılır. Ayrıntı: docs/SENSOR_PROTOCOL.md.';

  @override
  String get hwStartHint => 'Sayaçlar oturum başlatılınca ilerler.';
}
