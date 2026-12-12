import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'G-TECH'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Kör Nokta Algılama ve Risk Uyarı Sistemi'**
  String get appSubtitle;

  /// No description provided for @teamName.
  ///
  /// In tr, this message translates to:
  /// **'G-TECH DENEYAP Teknoloji Takımı'**
  String get teamName;

  /// No description provided for @researchBadge.
  ///
  /// In tr, this message translates to:
  /// **'Araştırma prototipi'**
  String get researchBadge;

  /// No description provided for @researchDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bu uygulama eğitim ve araştırma prototipidir. Sertifikalı bir güvenlik sistemi değildir; gerçek trafikte güvenlik amacıyla kullanılmamalıdır.'**
  String get researchDisclaimer;

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get edit;

  /// No description provided for @duplicate.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get duplicate;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @start.
  ///
  /// In tr, this message translates to:
  /// **'Başlat'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get stop;

  /// No description provided for @pause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get resume;

  /// No description provided for @reset.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get reset;

  /// No description provided for @stepOnce.
  ///
  /// In tr, this message translates to:
  /// **'Adım at'**
  String get stepOnce;

  /// No description provided for @next.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get next;

  /// No description provided for @back.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @done.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get done;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get remove;

  /// No description provided for @exportAction.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktar'**
  String get exportAction;

  /// No description provided for @importAction.
  ///
  /// In tr, this message translates to:
  /// **'İçe al'**
  String get importAction;

  /// No description provided for @share.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get share;

  /// No description provided for @select.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get select;

  /// No description provided for @active.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get active;

  /// No description provided for @all.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get all;

  /// No description provided for @details.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılar'**
  String get details;

  /// No description provided for @noData.
  ///
  /// In tr, this message translates to:
  /// **'Veri yok'**
  String get noData;

  /// No description provided for @notMeasured.
  ///
  /// In tr, this message translates to:
  /// **'ölçülmedi'**
  String get notMeasured;

  /// No description provided for @unknown.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmiyor'**
  String get unknown;

  /// No description provided for @syntheticTag.
  ///
  /// In tr, this message translates to:
  /// **'SENTETİK'**
  String get syntheticTag;

  /// No description provided for @realTag.
  ///
  /// In tr, this message translates to:
  /// **'GERÇEK'**
  String get realTag;

  /// No description provided for @sampleTag.
  ///
  /// In tr, this message translates to:
  /// **'ÖRNEK'**
  String get sampleTag;

  /// No description provided for @experimentalTag.
  ///
  /// In tr, this message translates to:
  /// **'DENEYSEL'**
  String get experimentalTag;

  /// No description provided for @estimateTag.
  ///
  /// In tr, this message translates to:
  /// **'TAHMİN'**
  String get estimateTag;

  /// No description provided for @simulationTag.
  ///
  /// In tr, this message translates to:
  /// **'SİMÜLASYON'**
  String get simulationTag;

  /// No description provided for @saved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get saved;

  /// No description provided for @deleted.
  ///
  /// In tr, this message translates to:
  /// **'Silindi'**
  String get deleted;

  /// No description provided for @copiedToClipboard.
  ///
  /// In tr, this message translates to:
  /// **'Panoya kopyalandı'**
  String get copiedToClipboard;

  /// No description provided for @errorWithMessage.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Silinsin mi?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" kalıcı olarak silinecek.'**
  String confirmDeleteBody(String name);

  /// No description provided for @valueWithUnit.
  ///
  /// In tr, this message translates to:
  /// **'{value} {unit}'**
  String valueWithUnit(String unit, String value);

  /// No description provided for @navDashboard.
  ///
  /// In tr, this message translates to:
  /// **'Panel'**
  String get navDashboard;

  /// No description provided for @navRadar.
  ///
  /// In tr, this message translates to:
  /// **'Radar'**
  String get navRadar;

  /// No description provided for @navSimulation.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon'**
  String get navSimulation;

  /// No description provided for @navVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araçlar'**
  String get navVehicles;

  /// No description provided for @navMore.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get navMore;

  /// No description provided for @titleDashboard.
  ///
  /// In tr, this message translates to:
  /// **'Ana kontrol paneli'**
  String get titleDashboard;

  /// No description provided for @titleVehicleProfiles.
  ///
  /// In tr, this message translates to:
  /// **'Araç profilleri'**
  String get titleVehicleProfiles;

  /// No description provided for @titleGeometryEditor.
  ///
  /// In tr, this message translates to:
  /// **'Araç tasarımı ve geometri'**
  String get titleGeometryEditor;

  /// No description provided for @titleSensorLayout.
  ///
  /// In tr, this message translates to:
  /// **'Sensör yerleşimi'**
  String get titleSensorLayout;

  /// No description provided for @titleRadar.
  ///
  /// In tr, this message translates to:
  /// **'Canlı radar'**
  String get titleRadar;

  /// No description provided for @titleSimulationLab.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon laboratuvarı'**
  String get titleSimulationLab;

  /// No description provided for @titleScenarioEditor.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo oluşturma'**
  String get titleScenarioEditor;

  /// No description provided for @titleCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera ve yapay zekâ'**
  String get titleCamera;

  /// No description provided for @titleSensorCenter.
  ///
  /// In tr, this message translates to:
  /// **'Sensör yönetim merkezi'**
  String get titleSensorCenter;

  /// No description provided for @titleFusion.
  ///
  /// In tr, this message translates to:
  /// **'Sensör füzyonu analizi'**
  String get titleFusion;

  /// No description provided for @titleTracking.
  ///
  /// In tr, this message translates to:
  /// **'Nesne takibi'**
  String get titleTracking;

  /// No description provided for @titleRisk.
  ///
  /// In tr, this message translates to:
  /// **'Risk analizi'**
  String get titleRisk;

  /// No description provided for @titleAlertHistory.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı geçmişi'**
  String get titleAlertHistory;

  /// No description provided for @titleCalibration.
  ///
  /// In tr, this message translates to:
  /// **'Kalibrasyon merkezi'**
  String get titleCalibration;

  /// No description provided for @titleTestCenter.
  ///
  /// In tr, this message translates to:
  /// **'Test ve doğrulama merkezi'**
  String get titleTestCenter;

  /// No description provided for @titleStatistics.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get titleStatistics;

  /// No description provided for @titleReports.
  ///
  /// In tr, this message translates to:
  /// **'Rapor yönetimi'**
  String get titleReports;

  /// No description provided for @titleSystemHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sistem sağlığı ve hatalar'**
  String get titleSystemHealth;

  /// No description provided for @titleSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get titleSettings;

  /// No description provided for @titleAbout.
  ///
  /// In tr, this message translates to:
  /// **'Proje ve ekip'**
  String get titleAbout;

  /// No description provided for @titleMountingGuide.
  ///
  /// In tr, this message translates to:
  /// **'Teknik montaj rehberi'**
  String get titleMountingGuide;

  /// No description provided for @titleOnboarding.
  ///
  /// In tr, this message translates to:
  /// **'İlk kurulum'**
  String get titleOnboarding;

  /// No description provided for @sectionPerception.
  ///
  /// In tr, this message translates to:
  /// **'Algılama'**
  String get sectionPerception;

  /// No description provided for @sectionVehicle.
  ///
  /// In tr, this message translates to:
  /// **'Araç ve sensörler'**
  String get sectionVehicle;

  /// No description provided for @sectionData.
  ///
  /// In tr, this message translates to:
  /// **'Test ve veriler'**
  String get sectionData;

  /// No description provided for @sectionApp.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama'**
  String get sectionApp;

  /// No description provided for @vehicleTypeCar.
  ///
  /// In tr, this message translates to:
  /// **'Otomobil'**
  String get vehicleTypeCar;

  /// No description provided for @vehicleTypeMotorcycle.
  ///
  /// In tr, this message translates to:
  /// **'Motosiklet'**
  String get vehicleTypeMotorcycle;

  /// No description provided for @vehicleTypeMinibus.
  ///
  /// In tr, this message translates to:
  /// **'Minibüs'**
  String get vehicleTypeMinibus;

  /// No description provided for @vehicleTypePanelVan.
  ///
  /// In tr, this message translates to:
  /// **'Panelvan'**
  String get vehicleTypePanelVan;

  /// No description provided for @vehicleTypePickup.
  ///
  /// In tr, this message translates to:
  /// **'Kamyonet'**
  String get vehicleTypePickup;

  /// No description provided for @vehicleTypeTruck.
  ///
  /// In tr, this message translates to:
  /// **'Kamyon'**
  String get vehicleTypeTruck;

  /// No description provided for @vehicleTypeBus.
  ///
  /// In tr, this message translates to:
  /// **'Otobüs'**
  String get vehicleTypeBus;

  /// No description provided for @vehicleTypeTractor.
  ///
  /// In tr, this message translates to:
  /// **'Çekici'**
  String get vehicleTypeTractor;

  /// No description provided for @vehicleTypeTractorTrailer.
  ///
  /// In tr, this message translates to:
  /// **'Treylerli araç'**
  String get vehicleTypeTractorTrailer;

  /// No description provided for @vehicleTypeConstructionMachine.
  ///
  /// In tr, this message translates to:
  /// **'İş makinesi'**
  String get vehicleTypeConstructionMachine;

  /// No description provided for @vehicleTypeCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel araç'**
  String get vehicleTypeCustom;

  /// No description provided for @sensorTypeCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get sensorTypeCamera;

  /// No description provided for @sensorTypeRadar.
  ///
  /// In tr, this message translates to:
  /// **'Radar'**
  String get sensorTypeRadar;

  /// No description provided for @sensorTypeLidar.
  ///
  /// In tr, this message translates to:
  /// **'LiDAR'**
  String get sensorTypeLidar;

  /// No description provided for @sensorTypeUltrasonic.
  ///
  /// In tr, this message translates to:
  /// **'Ultrasonik'**
  String get sensorTypeUltrasonic;

  /// No description provided for @sensorTypeTof.
  ///
  /// In tr, this message translates to:
  /// **'ToF'**
  String get sensorTypeTof;

  /// No description provided for @sensorTypeImu.
  ///
  /// In tr, this message translates to:
  /// **'IMU'**
  String get sensorTypeImu;

  /// No description provided for @sensorTypeGps.
  ///
  /// In tr, this message translates to:
  /// **'GPS/GNSS'**
  String get sensorTypeGps;

  /// No description provided for @sensorTypeMagnetometer.
  ///
  /// In tr, this message translates to:
  /// **'Manyetometre'**
  String get sensorTypeMagnetometer;

  /// No description provided for @sensorTypeWheelSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Tekerlek hızı'**
  String get sensorTypeWheelSpeed;

  /// No description provided for @sensorTypeSteeringAngle.
  ///
  /// In tr, this message translates to:
  /// **'Direksiyon açısı'**
  String get sensorTypeSteeringAngle;

  /// No description provided for @sensorTypeArticulationAngle.
  ///
  /// In tr, this message translates to:
  /// **'Mafsal açısı'**
  String get sensorTypeArticulationAngle;

  /// No description provided for @sensorTypeAmbientLight.
  ///
  /// In tr, this message translates to:
  /// **'Ortam ışığı'**
  String get sensorTypeAmbientLight;

  /// No description provided for @sensorTypeRain.
  ///
  /// In tr, this message translates to:
  /// **'Yağmur'**
  String get sensorTypeRain;

  /// No description provided for @sensorTypeTemperature.
  ///
  /// In tr, this message translates to:
  /// **'Sıcaklık'**
  String get sensorTypeTemperature;

  /// No description provided for @sensorTypeHumidity.
  ///
  /// In tr, this message translates to:
  /// **'Nem'**
  String get sensorTypeHumidity;

  /// No description provided for @sensorTypeVibration.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get sensorTypeVibration;

  /// No description provided for @sensorTypePower.
  ///
  /// In tr, this message translates to:
  /// **'Güç ve enerji'**
  String get sensorTypePower;

  /// No description provided for @objectClassUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen nesne'**
  String get objectClassUnknown;

  /// No description provided for @objectClassPedestrian.
  ///
  /// In tr, this message translates to:
  /// **'Yaya'**
  String get objectClassPedestrian;

  /// No description provided for @objectClassBicycle.
  ///
  /// In tr, this message translates to:
  /// **'Bisiklet'**
  String get objectClassBicycle;

  /// No description provided for @objectClassMotorcycle.
  ///
  /// In tr, this message translates to:
  /// **'Motosiklet'**
  String get objectClassMotorcycle;

  /// No description provided for @objectClassCar.
  ///
  /// In tr, this message translates to:
  /// **'Otomobil'**
  String get objectClassCar;

  /// No description provided for @objectClassTruck.
  ///
  /// In tr, this message translates to:
  /// **'Kamyon'**
  String get objectClassTruck;

  /// No description provided for @objectClassBus.
  ///
  /// In tr, this message translates to:
  /// **'Otobüs'**
  String get objectClassBus;

  /// No description provided for @objectClassAnimal.
  ///
  /// In tr, this message translates to:
  /// **'Hayvan'**
  String get objectClassAnimal;

  /// No description provided for @objectClassStaticObstacle.
  ///
  /// In tr, this message translates to:
  /// **'Sabit engel'**
  String get objectClassStaticObstacle;

  /// No description provided for @objectClassBarrier.
  ///
  /// In tr, this message translates to:
  /// **'Bariyer'**
  String get objectClassBarrier;

  /// No description provided for @objectClassWall.
  ///
  /// In tr, this message translates to:
  /// **'Duvar'**
  String get objectClassWall;

  /// No description provided for @objectClassTrafficCone.
  ///
  /// In tr, this message translates to:
  /// **'Trafik konisi'**
  String get objectClassTrafficCone;

  /// No description provided for @riskNone.
  ///
  /// In tr, this message translates to:
  /// **'Risk yok'**
  String get riskNone;

  /// No description provided for @riskLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük risk'**
  String get riskLow;

  /// No description provided for @riskMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta risk'**
  String get riskMedium;

  /// No description provided for @riskHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek risk'**
  String get riskHigh;

  /// No description provided for @riskCritical.
  ///
  /// In tr, this message translates to:
  /// **'Kritik risk'**
  String get riskCritical;

  /// No description provided for @riskInsufficientData.
  ///
  /// In tr, this message translates to:
  /// **'Veri yetersiz'**
  String get riskInsufficientData;

  /// No description provided for @riskSensorFault.
  ///
  /// In tr, this message translates to:
  /// **'Sensör arızası'**
  String get riskSensorFault;

  /// No description provided for @sideLeft.
  ///
  /// In tr, this message translates to:
  /// **'Sol'**
  String get sideLeft;

  /// No description provided for @sideRight.
  ///
  /// In tr, this message translates to:
  /// **'Sağ'**
  String get sideRight;

  /// No description provided for @sideFront.
  ///
  /// In tr, this message translates to:
  /// **'Ön'**
  String get sideFront;

  /// No description provided for @sideRear.
  ///
  /// In tr, this message translates to:
  /// **'Arka'**
  String get sideRear;

  /// No description provided for @modeFullSimulation.
  ///
  /// In tr, this message translates to:
  /// **'Tam simülasyon'**
  String get modeFullSimulation;

  /// No description provided for @modePhoneSensors.
  ///
  /// In tr, this message translates to:
  /// **'Telefon sensörleri'**
  String get modePhoneSensors;

  /// No description provided for @modeHybrid.
  ///
  /// In tr, this message translates to:
  /// **'Hibrit'**
  String get modeHybrid;

  /// No description provided for @modeReplay.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt oynatma'**
  String get modeReplay;

  /// No description provided for @modeFullSimulationDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bütün sensör verileri yazılımla üretilir. İzin ve donanım gerektirmez.'**
  String get modeFullSimulationDesc;

  /// No description provided for @modePhoneSensorsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun fiziksel sensörlerinden gerçek veri okunur.'**
  String get modePhoneSensorsDesc;

  /// No description provided for @modeHybridDesc.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek telefon sensörleri ve sanal sensörler birlikte çalışır; veriler ayrı işaretlenir.'**
  String get modeHybridDesc;

  /// No description provided for @modeReplayDesc.
  ///
  /// In tr, this message translates to:
  /// **'Önceden kaydedilmiş bir oturum yeniden oynatılır.'**
  String get modeReplayDesc;

  /// No description provided for @sourcePhone.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get sourcePhone;

  /// No description provided for @sourceSimulated.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon'**
  String get sourceSimulated;

  /// No description provided for @sourceReplay.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt'**
  String get sourceReplay;

  /// No description provided for @sourceExternal.
  ///
  /// In tr, this message translates to:
  /// **'Harici donanım'**
  String get sourceExternal;

  /// No description provided for @reasonInBlindSpot.
  ///
  /// In tr, this message translates to:
  /// **'{side} kör noktada {object}'**
  String reasonInBlindSpot(String object, String side);

  /// No description provided for @reasonApproachingInBlindSpot.
  ///
  /// In tr, this message translates to:
  /// **'{side} kör noktaya yaklaşan {object}'**
  String reasonApproachingInBlindSpot(String object, String side);

  /// No description provided for @reasonManeuverTowardObject.
  ///
  /// In tr, this message translates to:
  /// **'Manevra yönünde ({side}) {object} var'**
  String reasonManeuverTowardObject(String object, String side);

  /// No description provided for @reasonTurnPathConflict.
  ///
  /// In tr, this message translates to:
  /// **'Dönüş alanı ile {object} konumunun tahmini kesişimi ({side})'**
  String reasonTurnPathConflict(String object, String side);

  /// No description provided for @reasonReversePathConflict.
  ///
  /// In tr, this message translates to:
  /// **'Geri manevra yolunda {object}'**
  String reasonReversePathConflict(String object);

  /// No description provided for @reasonCollisionCourse.
  ///
  /// In tr, this message translates to:
  /// **'{side} tarafta çarpışma geometrisi: {object}'**
  String reasonCollisionCourse(String object, String side);

  /// No description provided for @reasonCloseProximity.
  ///
  /// In tr, this message translates to:
  /// **'{side} tarafta çok yakın {object}'**
  String reasonCloseProximity(String object, String side);

  /// No description provided for @reasonMoveOffProximity.
  ///
  /// In tr, this message translates to:
  /// **'Kalkış alanında {object}'**
  String reasonMoveOffProximity(String object);

  /// No description provided for @reasonInWarningZone.
  ///
  /// In tr, this message translates to:
  /// **'{side} uyarı bölgesinde {object}'**
  String reasonInWarningZone(String object, String side);

  /// No description provided for @reasonLowConfidence.
  ///
  /// In tr, this message translates to:
  /// **'Düşük güvenilirlikli ölçüm'**
  String get reasonLowConfidence;

  /// No description provided for @reasonPredictedOnly.
  ///
  /// In tr, this message translates to:
  /// **'Konum tahmine dayanıyor (ölçüm yok)'**
  String get reasonPredictedOnly;

  /// No description provided for @reasonEstimatedRange.
  ///
  /// In tr, this message translates to:
  /// **'Mesafe ölçüm değil, kamera tahmini'**
  String get reasonEstimatedRange;

  /// No description provided for @reasonSensorFault.
  ///
  /// In tr, this message translates to:
  /// **'{side} tarafı izleyen sensörde arıza'**
  String reasonSensorFault(String side);

  /// No description provided for @reasonInsufficientData.
  ///
  /// In tr, this message translates to:
  /// **'Yetersiz sensör verisi nedeniyle risk değerlendirilemiyor ({side})'**
  String reasonInsufficientData(String side);

  /// No description provided for @speechCritical.
  ///
  /// In tr, this message translates to:
  /// **'Dikkat! {side} tarafta kritik risk.'**
  String speechCritical(String side);

  /// No description provided for @speechSensorFault.
  ///
  /// In tr, this message translates to:
  /// **'{side} sensöründe arıza.'**
  String speechSensorFault(String side);

  /// No description provided for @maneuverStationary.
  ///
  /// In tr, this message translates to:
  /// **'Duruyor'**
  String get maneuverStationary;

  /// No description provided for @maneuverStraight.
  ///
  /// In tr, this message translates to:
  /// **'Düz ilerliyor'**
  String get maneuverStraight;

  /// No description provided for @maneuverTurningLeft.
  ///
  /// In tr, this message translates to:
  /// **'Sola dönüyor'**
  String get maneuverTurningLeft;

  /// No description provided for @maneuverTurningRight.
  ///
  /// In tr, this message translates to:
  /// **'Sağa dönüyor'**
  String get maneuverTurningRight;

  /// No description provided for @maneuverLaneChangeLeft.
  ///
  /// In tr, this message translates to:
  /// **'Sola şerit değiştiriyor'**
  String get maneuverLaneChangeLeft;

  /// No description provided for @maneuverLaneChangeRight.
  ///
  /// In tr, this message translates to:
  /// **'Sağa şerit değiştiriyor'**
  String get maneuverLaneChangeRight;

  /// No description provided for @maneuverReversing.
  ///
  /// In tr, this message translates to:
  /// **'Geri gidiyor'**
  String get maneuverReversing;

  /// No description provided for @connDisabled.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get connDisabled;

  /// No description provided for @connConnecting.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanıyor'**
  String get connConnecting;

  /// No description provided for @connActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get connActive;

  /// No description provided for @connStale.
  ///
  /// In tr, this message translates to:
  /// **'Veri gecikiyor'**
  String get connStale;

  /// No description provided for @connFault.
  ///
  /// In tr, this message translates to:
  /// **'Veri yok / arıza'**
  String get connFault;

  /// No description provided for @connBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Görüş kapalı'**
  String get connBlocked;

  /// No description provided for @connDegraded.
  ///
  /// In tr, this message translates to:
  /// **'Gürültülü'**
  String get connDegraded;

  /// No description provided for @zoneKindBlindSpot.
  ///
  /// In tr, this message translates to:
  /// **'Kör nokta'**
  String get zoneKindBlindSpot;

  /// No description provided for @zoneKindWarning.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı bölgesi'**
  String get zoneKindWarning;

  /// No description provided for @zoneKindManeuver.
  ///
  /// In tr, this message translates to:
  /// **'Manevra alanı'**
  String get zoneKindManeuver;

  /// No description provided for @dataQualitySample.
  ///
  /// In tr, this message translates to:
  /// **'Örnek ölçüler (doğrulanmamış)'**
  String get dataQualitySample;

  /// No description provided for @dataQualityUserMeasured.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı ölçümü'**
  String get dataQualityUserMeasured;

  /// No description provided for @dataQualityVerified.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanmış veri'**
  String get dataQualityVerified;

  /// No description provided for @calibrationNotCalibrated.
  ///
  /// In tr, this message translates to:
  /// **'Kalibre edilmedi'**
  String get calibrationNotCalibrated;

  /// No description provided for @calibrationEstimated.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini'**
  String get calibrationEstimated;

  /// No description provided for @calibrationCalibrated.
  ///
  /// In tr, this message translates to:
  /// **'Kalibre edildi'**
  String get calibrationCalibrated;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'G-TECH\'e hoş geldiniz'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In tr, this message translates to:
  /// **'Farklı araç türlerinin kör noktalarındaki nesneleri algılayan, risk seviyesini hesaplayan ve sürücüyü uyaran bir sistemin mobil prototipi.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingSimTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önce simülasyon'**
  String get onboardingSimTitle;

  /// No description provided for @onboardingSimBody.
  ///
  /// In tr, this message translates to:
  /// **'Radar, LiDAR, ultrasonik, IMU ve GPS sensörleri yazılımla simüle edilir. Harici donanım veya internet gerekmez.'**
  String get onboardingSimBody;

  /// No description provided for @onboardingProfilesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Her araç için tek uygulama'**
  String get onboardingProfilesTitle;

  /// No description provided for @onboardingProfilesBody.
  ///
  /// In tr, this message translates to:
  /// **'Araç geometrisi, sensör konumları ve risk bölgeleri araç profilinden gelir. Profili değiştirdiğinizde radar ve risk bölgeleri de değişir.'**
  String get onboardingProfilesBody;

  /// No description provided for @onboardingSafetyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik uyarısı'**
  String get onboardingSafetyTitle;

  /// No description provided for @onboardingAccept.
  ///
  /// In tr, this message translates to:
  /// **'Okudum, anladım'**
  String get onboardingAccept;

  /// No description provided for @onboardingStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onboardingStart;

  /// No description provided for @dashActiveProfile.
  ///
  /// In tr, this message translates to:
  /// **'Etkin araç profili'**
  String get dashActiveProfile;

  /// No description provided for @dashMode.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma modu'**
  String get dashMode;

  /// No description provided for @dashTargets.
  ///
  /// In tr, this message translates to:
  /// **'Algılanan hedef'**
  String get dashTargets;

  /// No description provided for @dashSensors.
  ///
  /// In tr, this message translates to:
  /// **'Etkin sensör'**
  String get dashSensors;

  /// No description provided for @dashSensorsValue.
  ///
  /// In tr, this message translates to:
  /// **'{active} / {total}'**
  String dashSensorsValue(String active, String total);

  /// No description provided for @dashRisk.
  ///
  /// In tr, this message translates to:
  /// **'Risk seviyesi'**
  String get dashRisk;

  /// No description provided for @dashHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sistem sağlığı'**
  String get dashHealth;

  /// No description provided for @dashHealthOk.
  ///
  /// In tr, this message translates to:
  /// **'Sorun yok'**
  String get dashHealthOk;

  /// No description provided for @dashHealthIssues.
  ///
  /// In tr, this message translates to:
  /// **'{count} sensörde sorun'**
  String dashHealthIssues(String count);

  /// No description provided for @dashPerformance.
  ///
  /// In tr, this message translates to:
  /// **'İşlem performansı'**
  String get dashPerformance;

  /// No description provided for @dashPerformanceValue.
  ///
  /// In tr, this message translates to:
  /// **'{ms} ms · {hz} Hz'**
  String dashPerformanceValue(String hz, String ms);

  /// No description provided for @dashSessionIdle.
  ///
  /// In tr, this message translates to:
  /// **'Oturum çalışmıyor'**
  String get dashSessionIdle;

  /// No description provided for @dashSessionRunning.
  ///
  /// In tr, this message translates to:
  /// **'Oturum çalışıyor'**
  String get dashSessionRunning;

  /// No description provided for @dashSessionPaused.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı'**
  String get dashSessionPaused;

  /// No description provided for @dashSessionFinished.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo tamamlandı'**
  String get dashSessionFinished;

  /// No description provided for @dashOpenRadar.
  ///
  /// In tr, this message translates to:
  /// **'Radarı aç'**
  String get dashOpenRadar;

  /// No description provided for @dashQuickActions.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı işlemler'**
  String get dashQuickActions;

  /// No description provided for @dashTopRisks.
  ///
  /// In tr, this message translates to:
  /// **'Öne çıkan riskler'**
  String get dashTopRisks;

  /// No description provided for @dashNoRisks.
  ///
  /// In tr, this message translates to:
  /// **'Şu an bildirilen risk yok.'**
  String get dashNoRisks;

  /// No description provided for @dashEgoSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Araç hızı'**
  String get dashEgoSpeed;

  /// No description provided for @dashScenario.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo'**
  String get dashScenario;

  /// No description provided for @dashChangeProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profili değiştir'**
  String get dashChangeProfile;

  /// No description provided for @radarLayers.
  ///
  /// In tr, this message translates to:
  /// **'Katmanlar'**
  String get radarLayers;

  /// No description provided for @radarLayerZones.
  ///
  /// In tr, this message translates to:
  /// **'Risk bölgeleri'**
  String get radarLayerZones;

  /// No description provided for @radarLayerCoverage.
  ///
  /// In tr, this message translates to:
  /// **'Sensör kapsama alanları'**
  String get radarLayerCoverage;

  /// No description provided for @radarLayerRaw.
  ///
  /// In tr, this message translates to:
  /// **'Ham algılamalar'**
  String get radarLayerRaw;

  /// No description provided for @radarLayerPredictions.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini hareket yolları'**
  String get radarLayerPredictions;

  /// No description provided for @radarLayerTruth.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek konumlar (yalnızca simülasyon)'**
  String get radarLayerTruth;

  /// No description provided for @radarLayerLanes.
  ///
  /// In tr, this message translates to:
  /// **'Yol ve şeritler'**
  String get radarLayerLanes;

  /// No description provided for @radarResetView.
  ///
  /// In tr, this message translates to:
  /// **'Görünümü sıfırla'**
  String get radarResetView;

  /// No description provided for @radarZoomIn.
  ///
  /// In tr, this message translates to:
  /// **'Yakınlaştır'**
  String get radarZoomIn;

  /// No description provided for @radarZoomOut.
  ///
  /// In tr, this message translates to:
  /// **'Uzaklaştır'**
  String get radarZoomOut;

  /// No description provided for @radarNoSession.
  ///
  /// In tr, this message translates to:
  /// **'Radar verisi için bir oturum başlatın.'**
  String get radarNoSession;

  /// No description provided for @radarTrackTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedef #{id}'**
  String radarTrackTitle(String id);

  /// No description provided for @radarDistance.
  ///
  /// In tr, this message translates to:
  /// **'Mesafe'**
  String get radarDistance;

  /// No description provided for @radarSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Hız'**
  String get radarSpeed;

  /// No description provided for @radarRelativeSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşma hızı'**
  String get radarRelativeSpeed;

  /// No description provided for @radarHeading.
  ///
  /// In tr, this message translates to:
  /// **'Hareket yönü'**
  String get radarHeading;

  /// No description provided for @radarTrackAge.
  ///
  /// In tr, this message translates to:
  /// **'Takip süresi'**
  String get radarTrackAge;

  /// No description provided for @radarLastSeen.
  ///
  /// In tr, this message translates to:
  /// **'Son ölçüm'**
  String get radarLastSeen;

  /// No description provided for @radarConfidence.
  ///
  /// In tr, this message translates to:
  /// **'Takip güveni'**
  String get radarConfidence;

  /// No description provided for @radarClassConfidence.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf güveni'**
  String get radarClassConfidence;

  /// No description provided for @radarSensors.
  ///
  /// In tr, this message translates to:
  /// **'Katkı veren sensörler'**
  String get radarSensors;

  /// No description provided for @radarTtc.
  ///
  /// In tr, this message translates to:
  /// **'Çarpışmaya kalan süre (TTC)'**
  String get radarTtc;

  /// No description provided for @radarTtcNone.
  ///
  /// In tr, this message translates to:
  /// **'Çarpışma geometrisi yok'**
  String get radarTtcNone;

  /// No description provided for @radarMinDistance.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini en küçük mesafe'**
  String get radarMinDistance;

  /// No description provided for @radarPositionStd.
  ///
  /// In tr, this message translates to:
  /// **'Konum belirsizliği'**
  String get radarPositionStd;

  /// No description provided for @radarCoasting.
  ///
  /// In tr, this message translates to:
  /// **'Konum tahmine dayanıyor'**
  String get radarCoasting;

  /// No description provided for @radarBearingAmbiguous.
  ///
  /// In tr, this message translates to:
  /// **'Yön bilinmiyor (yalnızca mesafe ölçümü)'**
  String get radarBearingAmbiguous;

  /// No description provided for @radarScale.
  ///
  /// In tr, this message translates to:
  /// **'{meters} m'**
  String radarScale(String meters);

  /// No description provided for @agoSeconds.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} s önce'**
  String agoSeconds(String seconds);

  /// No description provided for @indicatorLeft.
  ///
  /// In tr, this message translates to:
  /// **'Sol sinyal'**
  String get indicatorLeft;

  /// No description provided for @indicatorRight.
  ///
  /// In tr, this message translates to:
  /// **'Sağ sinyal'**
  String get indicatorRight;

  /// No description provided for @gearReverse.
  ///
  /// In tr, this message translates to:
  /// **'Geri vites'**
  String get gearReverse;

  /// No description provided for @simScenario.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo'**
  String get simScenario;

  /// No description provided for @simChooseScenario.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo seç'**
  String get simChooseScenario;

  /// No description provided for @simBuiltInScenarios.
  ///
  /// In tr, this message translates to:
  /// **'Hazır senaryolar'**
  String get simBuiltInScenarios;

  /// No description provided for @simCustomScenarios.
  ///
  /// In tr, this message translates to:
  /// **'Kendi senaryolarım'**
  String get simCustomScenarios;

  /// No description provided for @simSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon hızı'**
  String get simSpeed;

  /// No description provided for @simSpeedValue.
  ///
  /// In tr, this message translates to:
  /// **'{factor}×'**
  String simSpeedValue(String factor);

  /// No description provided for @simTime.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo zamanı'**
  String get simTime;

  /// No description provided for @simTimeValue.
  ///
  /// In tr, this message translates to:
  /// **'{time} / {total} s'**
  String simTimeValue(String time, String total);

  /// No description provided for @simSeed.
  ///
  /// In tr, this message translates to:
  /// **'Tohum: {seed}'**
  String simSeed(String seed);

  /// No description provided for @simManualDrive.
  ///
  /// In tr, this message translates to:
  /// **'Elle sürüş'**
  String get simManualDrive;

  /// No description provided for @simManualDriveHint.
  ///
  /// In tr, this message translates to:
  /// **'Açıkken senaryodaki sürüş komutları yerine aşağıdaki değerler kullanılır.'**
  String get simManualDriveHint;

  /// No description provided for @simTargetSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Hedef hız'**
  String get simTargetSpeed;

  /// No description provided for @simSteering.
  ///
  /// In tr, this message translates to:
  /// **'Direksiyon'**
  String get simSteering;

  /// No description provided for @simEditMode.
  ///
  /// In tr, this message translates to:
  /// **'Sahneyi düzenle'**
  String get simEditMode;

  /// No description provided for @simEditHint.
  ///
  /// In tr, this message translates to:
  /// **'Nesneleri sürükleyerek taşıyın. Seçmek için dokunun.'**
  String get simEditHint;

  /// No description provided for @simAddObject.
  ///
  /// In tr, this message translates to:
  /// **'Nesne ekle'**
  String get simAddObject;

  /// No description provided for @simRemoveObject.
  ///
  /// In tr, this message translates to:
  /// **'Nesneyi kaldır'**
  String get simRemoveObject;

  /// No description provided for @simObjectSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Nesne hızı'**
  String get simObjectSpeed;

  /// No description provided for @simObjectHeading.
  ///
  /// In tr, this message translates to:
  /// **'Nesne yönü'**
  String get simObjectHeading;

  /// No description provided for @simSaveScenario.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo olarak kaydet'**
  String get simSaveScenario;

  /// No description provided for @simScenarioName.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo adı'**
  String get simScenarioName;

  /// No description provided for @simScenarioSaved.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo kaydedildi'**
  String get simScenarioSaved;

  /// No description provided for @simEnvironment.
  ///
  /// In tr, this message translates to:
  /// **'Ortam koşulları'**
  String get simEnvironment;

  /// No description provided for @simLight.
  ///
  /// In tr, this message translates to:
  /// **'Işık'**
  String get simLight;

  /// No description provided for @simRain.
  ///
  /// In tr, this message translates to:
  /// **'Yağmur'**
  String get simRain;

  /// No description provided for @simFog.
  ///
  /// In tr, this message translates to:
  /// **'Sis'**
  String get simFog;

  /// No description provided for @simEnvironmentNote.
  ///
  /// In tr, this message translates to:
  /// **'Ortam etkileri temsilîdir; gerçek sensör performansını göstermez.'**
  String get simEnvironmentNote;

  /// No description provided for @simUsesProfile.
  ///
  /// In tr, this message translates to:
  /// **'Bu senaryo şu profille çalışır: {name}'**
  String simUsesProfile(String name);

  /// No description provided for @simExpectHazard.
  ///
  /// In tr, this message translates to:
  /// **'Beklenti: tehlike uyarısı'**
  String get simExpectHazard;

  /// No description provided for @simExpectNoHazard.
  ///
  /// In tr, this message translates to:
  /// **'Beklenti: tehlike uyarısı yok'**
  String get simExpectNoHazard;

  /// No description provided for @simExpectFault.
  ///
  /// In tr, this message translates to:
  /// **'Beklenti: sensör arızası bildirimi'**
  String get simExpectFault;

  /// No description provided for @simFinished.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo tamamlandı. Yeniden başlatmak için sıfırlayın.'**
  String get simFinished;

  /// No description provided for @simControls.
  ///
  /// In tr, this message translates to:
  /// **'Kontroller'**
  String get simControls;

  /// No description provided for @vehBuiltIn.
  ///
  /// In tr, this message translates to:
  /// **'Hazır profil'**
  String get vehBuiltIn;

  /// No description provided for @vehCustom.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı profili'**
  String get vehCustom;

  /// No description provided for @vehSetActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin profil yap'**
  String get vehSetActive;

  /// No description provided for @vehIsActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin profil'**
  String get vehIsActive;

  /// No description provided for @vehNewProfile.
  ///
  /// In tr, this message translates to:
  /// **'Yeni profil'**
  String get vehNewProfile;

  /// No description provided for @vehName.
  ///
  /// In tr, this message translates to:
  /// **'Profil adı'**
  String get vehName;

  /// No description provided for @vehBrand.
  ///
  /// In tr, this message translates to:
  /// **'Marka'**
  String get vehBrand;

  /// No description provided for @vehModel.
  ///
  /// In tr, this message translates to:
  /// **'Model'**
  String get vehModel;

  /// No description provided for @vehType.
  ///
  /// In tr, this message translates to:
  /// **'Araç türü'**
  String get vehType;

  /// No description provided for @vehLength.
  ///
  /// In tr, this message translates to:
  /// **'Uzunluk'**
  String get vehLength;

  /// No description provided for @vehWidth.
  ///
  /// In tr, this message translates to:
  /// **'Genişlik'**
  String get vehWidth;

  /// No description provided for @vehHeight.
  ///
  /// In tr, this message translates to:
  /// **'Yükseklik'**
  String get vehHeight;

  /// No description provided for @vehWheelbase.
  ///
  /// In tr, this message translates to:
  /// **'Dingil mesafesi'**
  String get vehWheelbase;

  /// No description provided for @vehFrontOverhang.
  ///
  /// In tr, this message translates to:
  /// **'Ön çıkıntı'**
  String get vehFrontOverhang;

  /// No description provided for @vehRearOverhang.
  ///
  /// In tr, this message translates to:
  /// **'Arka çıkıntı'**
  String get vehRearOverhang;

  /// No description provided for @vehTurnRadius.
  ///
  /// In tr, this message translates to:
  /// **'Minimum dönüş yarıçapı'**
  String get vehTurnRadius;

  /// No description provided for @vehMaxSteer.
  ///
  /// In tr, this message translates to:
  /// **'En büyük direksiyon açısı'**
  String get vehMaxSteer;

  /// No description provided for @vehTrailer.
  ///
  /// In tr, this message translates to:
  /// **'Treyler'**
  String get vehTrailer;

  /// No description provided for @vehHasTrailer.
  ///
  /// In tr, this message translates to:
  /// **'Treyler bağlı'**
  String get vehHasTrailer;

  /// No description provided for @vehTrailerLength.
  ///
  /// In tr, this message translates to:
  /// **'Treyler uzunluğu'**
  String get vehTrailerLength;

  /// No description provided for @vehTrailerWidth.
  ///
  /// In tr, this message translates to:
  /// **'Treyler genişliği'**
  String get vehTrailerWidth;

  /// No description provided for @vehKingpinToAxle.
  ///
  /// In tr, this message translates to:
  /// **'Mafsal–aks mesafesi'**
  String get vehKingpinToAxle;

  /// No description provided for @vehSensorCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} sensör'**
  String vehSensorCount(String count);

  /// No description provided for @vehZoneCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} risk bölgesi'**
  String vehZoneCount(String count);

  /// No description provided for @vehDimensions.
  ///
  /// In tr, this message translates to:
  /// **'{length} × {width} m'**
  String vehDimensions(String length, String width);

  /// No description provided for @vehCopySuffix.
  ///
  /// In tr, this message translates to:
  /// **'{name} (kopya)'**
  String vehCopySuffix(String name);

  /// No description provided for @vehBuiltInReadOnly.
  ///
  /// In tr, this message translates to:
  /// **'Hazır profiller değiştirilemez. Düzenlemek için kopyalayın.'**
  String get vehBuiltInReadOnly;

  /// No description provided for @vehAutoZones.
  ///
  /// In tr, this message translates to:
  /// **'Risk bölgelerini ölçülerden otomatik türet'**
  String get vehAutoZones;

  /// No description provided for @vehAutoSensors.
  ///
  /// In tr, this message translates to:
  /// **'Sensör yerleşimini ölçülerden otomatik türet'**
  String get vehAutoSensors;

  /// No description provided for @vehPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get vehPreview;

  /// No description provided for @vehExportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profil JSON'**
  String get vehExportTitle;

  /// No description provided for @vehImportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profil içe al'**
  String get vehImportTitle;

  /// No description provided for @vehImportHint.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılmış profil JSON metnini yapıştırın.'**
  String get vehImportHint;

  /// No description provided for @vehImportInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir profil değil: {message}'**
  String vehImportInvalid(String message);

  /// No description provided for @vehCannotDeleteActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin profil silinemez.'**
  String get vehCannotDeleteActive;

  /// No description provided for @vehEditGeometry.
  ///
  /// In tr, this message translates to:
  /// **'Geometriyi düzenle'**
  String get vehEditGeometry;

  /// No description provided for @vehEditSensors.
  ///
  /// In tr, this message translates to:
  /// **'Sensörleri düzenle'**
  String get vehEditSensors;

  /// No description provided for @errDimensionsMustBePositive.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüler sıfırdan büyük olmalı.'**
  String get errDimensionsMustBePositive;

  /// No description provided for @errWheelbaseMustBePositive.
  ///
  /// In tr, this message translates to:
  /// **'Dingil mesafesi sıfırdan büyük olmalı.'**
  String get errWheelbaseMustBePositive;

  /// No description provided for @errOverhangMustNotBeNegative.
  ///
  /// In tr, this message translates to:
  /// **'Çıkıntılar negatif olamaz.'**
  String get errOverhangMustNotBeNegative;

  /// No description provided for @errLengthMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Uzunluk; dingil mesafesi, ön ve arka çıkıntının toplamına eşit olmalı.'**
  String get errLengthMismatch;

  /// No description provided for @errTurnRadiusTooSmall.
  ///
  /// In tr, this message translates to:
  /// **'Dönüş yarıçapı dingil mesafesinden küçük olamaz.'**
  String get errTurnRadiusTooSmall;

  /// No description provided for @errTrailerDimensionsInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Treyler ölçüleri geçersiz.'**
  String get errTrailerDimensionsInvalid;

  /// No description provided for @errNameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Ad gerekli.'**
  String get errNameRequired;

  /// No description provided for @errInvalidNumber.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı girin.'**
  String get errInvalidNumber;

  /// No description provided for @sensPosition.
  ///
  /// In tr, this message translates to:
  /// **'Konum (x, y, z)'**
  String get sensPosition;

  /// No description provided for @sensYaw.
  ///
  /// In tr, this message translates to:
  /// **'Montaj açısı'**
  String get sensYaw;

  /// No description provided for @sensFov.
  ///
  /// In tr, this message translates to:
  /// **'Görüş açısı'**
  String get sensFov;

  /// No description provided for @sensRange.
  ///
  /// In tr, this message translates to:
  /// **'Menzil'**
  String get sensRange;

  /// No description provided for @sensMinRange.
  ///
  /// In tr, this message translates to:
  /// **'Minimum menzil'**
  String get sensMinRange;

  /// No description provided for @sensMaxRange.
  ///
  /// In tr, this message translates to:
  /// **'Maksimum menzil'**
  String get sensMaxRange;

  /// No description provided for @sensRate.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm sıklığı'**
  String get sensRate;

  /// No description provided for @sensLatency.
  ///
  /// In tr, this message translates to:
  /// **'Gecikme'**
  String get sensLatency;

  /// No description provided for @sensNoise.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm gürültüsü'**
  String get sensNoise;

  /// No description provided for @sensMissProbability.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırma olasılığı'**
  String get sensMissProbability;

  /// No description provided for @sensFalseAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış hedef oranı'**
  String get sensFalseAlarm;

  /// No description provided for @sensBeams.
  ///
  /// In tr, this message translates to:
  /// **'Işın sayısı'**
  String get sensBeams;

  /// No description provided for @sensSource.
  ///
  /// In tr, this message translates to:
  /// **'Veri kaynağı'**
  String get sensSource;

  /// No description provided for @sensLastData.
  ///
  /// In tr, this message translates to:
  /// **'Son veri'**
  String get sensLastData;

  /// No description provided for @sensLoss.
  ///
  /// In tr, this message translates to:
  /// **'Veri kaybı'**
  String get sensLoss;

  /// No description provided for @sensFrames.
  ///
  /// In tr, this message translates to:
  /// **'Alınan çerçeve'**
  String get sensFrames;

  /// No description provided for @sensNever.
  ///
  /// In tr, this message translates to:
  /// **'hiç gelmedi'**
  String get sensNever;

  /// No description provided for @sensEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Sensör etkin'**
  String get sensEnabled;

  /// No description provided for @sensNoneConfigured.
  ///
  /// In tr, this message translates to:
  /// **'Tanımlı sensör yok.'**
  String get sensNoneConfigured;

  /// No description provided for @sensNoDataVsNoTarget.
  ///
  /// In tr, this message translates to:
  /// **'\"Veri yok\", sensörden hiç ölçüm gelmediği anlamına gelir. Sensör çalışıp hedef görmüyorsa durum \"Etkin\" kalır.'**
  String get sensNoDataVsNoTarget;

  /// No description provided for @sensAdd.
  ///
  /// In tr, this message translates to:
  /// **'Sensör ekle'**
  String get sensAdd;

  /// No description provided for @sensName.
  ///
  /// In tr, this message translates to:
  /// **'Sensör adı'**
  String get sensName;

  /// No description provided for @sensId.
  ///
  /// In tr, this message translates to:
  /// **'Kimlik'**
  String get sensId;

  /// No description provided for @sensCalibration.
  ///
  /// In tr, this message translates to:
  /// **'Kalibrasyon'**
  String get sensCalibration;

  /// No description provided for @alertEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz uyarı kaydı yok.'**
  String get alertEmpty;

  /// No description provided for @alertFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get alertFilterAll;

  /// No description provided for @alertFilterSimulated.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon'**
  String get alertFilterSimulated;

  /// No description provided for @alertFilterReal.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek'**
  String get alertFilterReal;

  /// No description provided for @alertClearAll.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişi temizle'**
  String get alertClearAll;

  /// No description provided for @alertClearConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bütün uyarı geçmişi silinecek.'**
  String get alertClearConfirm;

  /// No description provided for @alertChannels.
  ///
  /// In tr, this message translates to:
  /// **'Kanallar'**
  String get alertChannels;

  /// No description provided for @channelVisual.
  ///
  /// In tr, this message translates to:
  /// **'Görsel'**
  String get channelVisual;

  /// No description provided for @channelSound.
  ///
  /// In tr, this message translates to:
  /// **'Ses'**
  String get channelSound;

  /// No description provided for @channelVibration.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get channelVibration;

  /// No description provided for @channelSpeech.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma'**
  String get channelSpeech;

  /// No description provided for @channelLog.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt'**
  String get channelLog;

  /// No description provided for @alertTtcValue.
  ///
  /// In tr, this message translates to:
  /// **'TTC {seconds} s'**
  String alertTtcValue(String seconds);

  /// No description provided for @alertDistanceValue.
  ///
  /// In tr, this message translates to:
  /// **'{meters} m'**
  String alertDistanceValue(String meters);

  /// No description provided for @setAppearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get setAppearance;

  /// No description provided for @setTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get setTheme;

  /// No description provided for @setThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get setThemeSystem;

  /// No description provided for @setThemeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get setThemeLight;

  /// No description provided for @setThemeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get setThemeDark;

  /// No description provided for @setLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get setLanguage;

  /// No description provided for @setLanguageTr.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get setLanguageTr;

  /// No description provided for @setLanguageEn.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get setLanguageEn;

  /// No description provided for @setSpeedUnit.
  ///
  /// In tr, this message translates to:
  /// **'Hız birimi'**
  String get setSpeedUnit;

  /// No description provided for @setAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Uyarılar'**
  String get setAlerts;

  /// No description provided for @setSound.
  ///
  /// In tr, this message translates to:
  /// **'Sesli uyarı'**
  String get setSound;

  /// No description provided for @setVibration.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get setVibration;

  /// No description provided for @setSpeech.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmalı uyarı'**
  String get setSpeech;

  /// No description provided for @setMinLevel.
  ///
  /// In tr, this message translates to:
  /// **'En düşük uyarı seviyesi'**
  String get setMinLevel;

  /// No description provided for @setMinLevelHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu seviyenin altındaki riskler yalnızca ekranda gösterilir.'**
  String get setMinLevelHint;

  /// No description provided for @setTestAlert.
  ///
  /// In tr, this message translates to:
  /// **'Uyarıyı dene'**
  String get setTestAlert;

  /// No description provided for @setRisk.
  ///
  /// In tr, this message translates to:
  /// **'Risk eşikleri'**
  String get setRisk;

  /// No description provided for @setRiskNote.
  ///
  /// In tr, this message translates to:
  /// **'Eşikler deneyseldir; saha verisiyle doğrulanmamıştır ve bir düzenlemeye uygunluk iddiası taşımaz.'**
  String get setRiskNote;

  /// No description provided for @setTtcCritical.
  ///
  /// In tr, this message translates to:
  /// **'Kritik TTC eşiği'**
  String get setTtcCritical;

  /// No description provided for @setTtcHigh.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek risk TTC eşiği'**
  String get setTtcHigh;

  /// No description provided for @setTtcMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta risk TTC eşiği'**
  String get setTtcMedium;

  /// No description provided for @setHighDistance.
  ///
  /// In tr, this message translates to:
  /// **'Yakın geçiş mesafesi'**
  String get setHighDistance;

  /// No description provided for @setProximity.
  ///
  /// In tr, this message translates to:
  /// **'Yakınlık mesafesi'**
  String get setProximity;

  /// No description provided for @setRestoreDefaults.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılanlara dön'**
  String get setRestoreDefaults;

  /// No description provided for @setPerformance.
  ///
  /// In tr, this message translates to:
  /// **'Performans'**
  String get setPerformance;

  /// No description provided for @setPerformanceMode.
  ///
  /// In tr, this message translates to:
  /// **'Performans modu'**
  String get setPerformanceMode;

  /// No description provided for @setPerformanceModeHint.
  ///
  /// In tr, this message translates to:
  /// **'Düşük donanımlı telefonlar için işlem sıklığını ve çizim ayrıntısını azaltır.'**
  String get setPerformanceModeHint;

  /// No description provided for @setData.
  ///
  /// In tr, this message translates to:
  /// **'Veri ve gizlilik'**
  String get setData;

  /// No description provided for @setRecordSessions.
  ///
  /// In tr, this message translates to:
  /// **'Oturumları kaydet'**
  String get setRecordSessions;

  /// No description provided for @setRecordSessionsHint.
  ///
  /// In tr, this message translates to:
  /// **'Sensör verileri yeniden oynatma için saklanır. Kamera görüntüleri kaydedilmez.'**
  String get setRecordSessionsHint;

  /// No description provided for @setRetention.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt saklama süresi'**
  String get setRetention;

  /// No description provided for @setRetentionDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String setRetentionDays(String days);

  /// No description provided for @setRetentionForever.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz'**
  String get setRetentionForever;

  /// No description provided for @setStorageUsed.
  ///
  /// In tr, this message translates to:
  /// **'Veri tabanı boyutu'**
  String get setStorageUsed;

  /// No description provided for @setClearHistory.
  ///
  /// In tr, this message translates to:
  /// **'Bütün geçmiş kayıtları sil'**
  String get setClearHistory;

  /// No description provided for @setClearHistoryConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Uyarılar, oturumlar, kayıtlar ve test sonuçları silinecek. Profiller ve ayarlar korunur.'**
  String get setClearHistoryConfirm;

  /// No description provided for @setPrivacyNote.
  ///
  /// In tr, this message translates to:
  /// **'Kamera görüntüsü ve konum verisi cihazdan çıkmaz. Uygulama hesap, bulut veya sunucu kullanmaz.'**
  String get setPrivacyNote;

  /// No description provided for @setShowOnboarding.
  ///
  /// In tr, this message translates to:
  /// **'İlk kurulum ekranını yeniden göster'**
  String get setShowOnboarding;

  /// No description provided for @modeChoose.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma modunu seç'**
  String get modeChoose;

  /// No description provided for @modeReplayHint.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt, Raporlar ekranından seçilir.'**
  String get modeReplayHint;

  /// No description provided for @modeReplayNote.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmiş bir oturumun sensör verileri yeniden işleniyor. Sonuçlar o kayıttaki verinin türünü (gerçek / sentetik) taşır; oynatmadaki uyarılar geçmişe yeniden yazılmaz.'**
  String get modeReplayNote;

  /// No description provided for @replayTag.
  ///
  /// In tr, this message translates to:
  /// **'KAYIT'**
  String get replayTag;

  /// No description provided for @repRecordHint.
  ///
  /// In tr, this message translates to:
  /// **'Açıkken her oturumun sensör verileri yeniden oynatma için saklanır. Kamera görüntüleri kaydedilmez.'**
  String get repRecordHint;

  /// No description provided for @repNoSessions.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıtlı oturum yok.'**
  String get repNoSessions;

  /// No description provided for @repSummaryOnly.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca özet (çerçeve kaydı yok)'**
  String get repSummaryOnly;

  /// No description provided for @repRecorded.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı'**
  String get repRecorded;

  /// No description provided for @repDuration.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get repDuration;

  /// No description provided for @repFrames.
  ///
  /// In tr, this message translates to:
  /// **'Çerçeve'**
  String get repFrames;

  /// No description provided for @repAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı'**
  String get repAlerts;

  /// No description provided for @repMaxLevel.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek seviye'**
  String get repMaxLevel;

  /// No description provided for @repPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oynat'**
  String get repPlay;

  /// No description provided for @repExportJson.
  ///
  /// In tr, this message translates to:
  /// **'JSON dışa aktar'**
  String get repExportJson;

  /// No description provided for @repExportFramesCsv.
  ///
  /// In tr, this message translates to:
  /// **'Çerçeveleri CSV dışa aktar'**
  String get repExportFramesCsv;

  /// No description provided for @repExportAlertsCsv.
  ///
  /// In tr, this message translates to:
  /// **'Uyarıları CSV dışa aktar'**
  String get repExportAlertsCsv;

  /// No description provided for @repExportAllSessions.
  ///
  /// In tr, this message translates to:
  /// **'Oturum özetlerini CSV dışa aktar'**
  String get repExportAllSessions;

  /// No description provided for @repExportAllAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Bütün uyarıları CSV dışa aktar'**
  String get repExportAllAlerts;

  /// No description provided for @repExported.
  ///
  /// In tr, this message translates to:
  /// **'{name} hazırlandı ({size})'**
  String repExported(String name, String size);

  /// No description provided for @repExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılamadı: {error}'**
  String repExportFailed(String error);

  /// No description provided for @repExportNote.
  ///
  /// In tr, this message translates to:
  /// **'Dosya, yalnızca sizin seçtiğiniz uygulamayla paylaşılır. Uygulama kendiliğinden hiçbir yere veri göndermez.'**
  String get repExportNote;

  /// No description provided for @repDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu oturum ve kayıtlı sensör verileri silinsin mi?'**
  String get repDeleteConfirm;

  /// No description provided for @repNoFrames.
  ///
  /// In tr, this message translates to:
  /// **'Bu oturumda oynatılacak çerçeve yok.'**
  String get repNoFrames;

  /// No description provided for @repReplaying.
  ///
  /// In tr, this message translates to:
  /// **'Oynatılıyor: {name}'**
  String repReplaying(String name);

  /// No description provided for @repReplayProgress.
  ///
  /// In tr, this message translates to:
  /// **'{time} / {total} s'**
  String repReplayProgress(String time, String total);

  /// No description provided for @repExitReplay.
  ///
  /// In tr, this message translates to:
  /// **'Oynatmadan çık'**
  String get repExitReplay;

  /// No description provided for @repOpenRadar.
  ///
  /// In tr, this message translates to:
  /// **'Radarda izle'**
  String get repOpenRadar;

  /// No description provided for @repReplayFinished.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt sonuna gelindi.'**
  String get repReplayFinished;

  /// No description provided for @repSessionOf.
  ///
  /// In tr, this message translates to:
  /// **'{mode} · {date}'**
  String repSessionOf(String date, String mode);

  /// No description provided for @modePhoneNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu modda araçta mesafe ölçen bir sensör yoktur. Telefon kendi hareketini ölçer; kamera açıksa nesneleri de algılar ama mesafeyi yalnızca tahmin eder. Bu yüzden bölgeler \"Veri yetersiz\" olarak bildirilir.'**
  String get modePhoneNote;

  /// No description provided for @anNoSession.
  ///
  /// In tr, this message translates to:
  /// **'Veri için bir oturum başlatın.'**
  String get anNoSession;

  /// No description provided for @anSinceStart.
  ///
  /// In tr, this message translates to:
  /// **'Oturum başından beri'**
  String get anSinceStart;

  /// No description provided for @anFramesProcessed.
  ///
  /// In tr, this message translates to:
  /// **'İşlenen sensör çerçevesi'**
  String get anFramesProcessed;

  /// No description provided for @anFramesDroppedStale.
  ///
  /// In tr, this message translates to:
  /// **'Atılan çerçeve (çok eski)'**
  String get anFramesDroppedStale;

  /// No description provided for @anFramesDroppedUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Atılan çerçeve (tanımsız sensör)'**
  String get anFramesDroppedUnknown;

  /// No description provided for @anDetections.
  ///
  /// In tr, this message translates to:
  /// **'Takibe verilen algılama'**
  String get anDetections;

  /// No description provided for @anOutliers.
  ///
  /// In tr, this message translates to:
  /// **'Atılan ölçüm (geçersiz / aykırı)'**
  String get anOutliers;

  /// No description provided for @anSelfDetections.
  ///
  /// In tr, this message translates to:
  /// **'Atılan ölçüm (aracın kendi gövdesi)'**
  String get anSelfDetections;

  /// No description provided for @anBySensor.
  ///
  /// In tr, this message translates to:
  /// **'Sensör başına katkı'**
  String get anBySensor;

  /// No description provided for @anDetectionCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} algılama'**
  String anDetectionCount(String count);

  /// No description provided for @anEgoEstimate.
  ///
  /// In tr, this message translates to:
  /// **'Araç hareket kestirimi'**
  String get anEgoEstimate;

  /// No description provided for @anEgoFromSensors.
  ///
  /// In tr, this message translates to:
  /// **'Sensörlerden kestirildi'**
  String get anEgoFromSensors;

  /// No description provided for @anYawRate.
  ///
  /// In tr, this message translates to:
  /// **'Sapma hızı'**
  String get anYawRate;

  /// No description provided for @anManeuver.
  ///
  /// In tr, this message translates to:
  /// **'Manevra'**
  String get anManeuver;

  /// No description provided for @anConfidence.
  ///
  /// In tr, this message translates to:
  /// **'Güven'**
  String get anConfidence;

  /// No description provided for @anTracks.
  ///
  /// In tr, this message translates to:
  /// **'Takipler'**
  String get anTracks;

  /// No description provided for @anTracksSummary.
  ///
  /// In tr, this message translates to:
  /// **'{confirmed} doğrulanmış · {tentative} aday · {coasting} tahminle sürüyor'**
  String anTracksSummary(String coasting, String confirmed, String tentative);

  /// No description provided for @anFusionNote.
  ///
  /// In tr, this message translates to:
  /// **'Her sensör yalnızca gerçekten ölçtüğü büyüklüğe katkı verir: radar konum ve radyal hız, LiDAR ve ultrasonik konum, kamera sınıf ve yön. Gerçek ve sentetik ölçümler aynı takipte birleştirilmez.'**
  String get anFusionNote;

  /// No description provided for @anNoTracks.
  ///
  /// In tr, this message translates to:
  /// **'Şu an takip edilen hedef yok.'**
  String get anNoTracks;

  /// No description provided for @anConfirmed.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulandı'**
  String get anConfirmed;

  /// No description provided for @anTentative.
  ///
  /// In tr, this message translates to:
  /// **'Aday'**
  String get anTentative;

  /// No description provided for @anPosition.
  ///
  /// In tr, this message translates to:
  /// **'Konum (x ileri, y sol)'**
  String get anPosition;

  /// No description provided for @anVelocity.
  ///
  /// In tr, this message translates to:
  /// **'Hız (yere göre)'**
  String get anVelocity;

  /// No description provided for @anRelVelocity.
  ///
  /// In tr, this message translates to:
  /// **'Bağıl hız (araca göre)'**
  String get anRelVelocity;

  /// No description provided for @anVelocityStd.
  ///
  /// In tr, this message translates to:
  /// **'Hız belirsizliği'**
  String get anVelocityStd;

  /// No description provided for @anHits.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm sayısı'**
  String get anHits;

  /// No description provided for @anXY.
  ///
  /// In tr, this message translates to:
  /// **'x {x} · y {y}'**
  String anXY(String x, String y);

  /// No description provided for @anMpsXY.
  ///
  /// In tr, this message translates to:
  /// **'x {x} · y {y} m/s'**
  String anMpsXY(String x, String y);

  /// No description provided for @anBySide.
  ///
  /// In tr, this message translates to:
  /// **'Taraflara göre'**
  String get anBySide;

  /// No description provided for @anAssessments.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmeler'**
  String get anAssessments;

  /// No description provided for @anNoAssessments.
  ///
  /// In tr, this message translates to:
  /// **'Şu an değerlendirme yok.'**
  String get anNoAssessments;

  /// No description provided for @anZoneLevel.
  ///
  /// In tr, this message translates to:
  /// **'Bölge düzeyi'**
  String get anZoneLevel;

  /// No description provided for @anCurrentDistance.
  ///
  /// In tr, this message translates to:
  /// **'Şu anki mesafe (gövdeler arası)'**
  String get anCurrentDistance;

  /// No description provided for @anClosingSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşma hızı'**
  String get anClosingSpeed;

  /// No description provided for @anTimeOfMinDistance.
  ///
  /// In tr, this message translates to:
  /// **'En yakın ana kalan süre'**
  String get anTimeOfMinDistance;

  /// No description provided for @anZones.
  ///
  /// In tr, this message translates to:
  /// **'Bölgeler'**
  String get anZones;

  /// No description provided for @anRiskNote.
  ///
  /// In tr, this message translates to:
  /// **'Risk eşikleri deneyseldir ve saha verisiyle doğrulanmamıştır. Risk motoru simülasyonun gerçek durumunu görmez; yalnızca sensör verisinden türetilen takipleri kullanır.'**
  String get anRiskNote;

  /// No description provided for @camPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Görüntü yalnızca bu cihazda, bellekte işlenir. Kaydedilmez ve hiçbir yere gönderilmez. Ses kaydı yapılmaz.'**
  String get camPrivacy;

  /// No description provided for @camModeRequired.
  ///
  /// In tr, this message translates to:
  /// **'Kamera yalnızca \"Telefon sensörleri\" ve \"Hibrit\" modunda kullanılır.'**
  String get camModeRequired;

  /// No description provided for @camUseInSession.
  ///
  /// In tr, this message translates to:
  /// **'Kamerayla nesne algıla'**
  String get camUseInSession;

  /// No description provided for @camUseInSessionDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kamera izni oturum başlatılınca istenir. Oturum duraklatılınca kamera kapanır.'**
  String get camUseInSessionDesc;

  /// No description provided for @camStartHint.
  ///
  /// In tr, this message translates to:
  /// **'Kamerayı açmak için oturumu başlatın.'**
  String get camStartHint;

  /// No description provided for @camOpening.
  ///
  /// In tr, this message translates to:
  /// **'Kamera açılıyor…'**
  String get camOpening;

  /// No description provided for @camAccessDenied.
  ///
  /// In tr, this message translates to:
  /// **'Kamera izni verilmedi. Kamera kullanılmıyor; uygulamanın geri kalanı çalışmaya devam eder.'**
  String get camAccessDenied;

  /// No description provided for @camAccessUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Kamera veya model kullanılamıyor.'**
  String get camAccessUnavailable;

  /// No description provided for @camModel.
  ///
  /// In tr, this message translates to:
  /// **'Model'**
  String get camModel;

  /// No description provided for @camFps.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarım hızı'**
  String get camFps;

  /// No description provided for @camFpsValue.
  ///
  /// In tr, this message translates to:
  /// **'{fps} kare/s'**
  String camFpsValue(String fps);

  /// No description provided for @camLatency.
  ///
  /// In tr, this message translates to:
  /// **'Kare başına gecikme'**
  String get camLatency;

  /// No description provided for @camMsValue.
  ///
  /// In tr, this message translates to:
  /// **'{ms} ms'**
  String camMsValue(String ms);

  /// No description provided for @camFrames.
  ///
  /// In tr, this message translates to:
  /// **'İşlenen kare'**
  String get camFrames;

  /// No description provided for @camError.
  ///
  /// In tr, this message translates to:
  /// **'Son hata'**
  String get camError;

  /// No description provided for @camDetections.
  ///
  /// In tr, this message translates to:
  /// **'Algılanan nesneler'**
  String get camDetections;

  /// No description provided for @camNoDetections.
  ///
  /// In tr, this message translates to:
  /// **'Son karede ilgili nesne algılanmadı.'**
  String get camNoDetections;

  /// No description provided for @camThreshold.
  ///
  /// In tr, this message translates to:
  /// **'En düşük güven puanı'**
  String get camThreshold;

  /// No description provided for @camBearing.
  ///
  /// In tr, this message translates to:
  /// **'Yön'**
  String get camBearing;

  /// No description provided for @camRangeEstimate.
  ///
  /// In tr, this message translates to:
  /// **'≈ {meters} m (tahmin)'**
  String camRangeEstimate(String meters);

  /// No description provided for @camNoRangeEstimate.
  ///
  /// In tr, this message translates to:
  /// **'mesafe tahmini yok'**
  String get camNoRangeEstimate;

  /// No description provided for @camAssumptionNote.
  ///
  /// In tr, this message translates to:
  /// **'Kameranın araçtaki konumu (arkada, ortada, geriye bakıyor) ve görüş açısı varsayımdır; kalibre edilmemiştir. Mesafe, nesnenin tipik boyundan hesaplanan kaba bir tahmindir; ölçüm değildir. Model sonuçlarının doğruluğu bu uygulamada ölçülmemiştir.'**
  String get camAssumptionNote;

  /// No description provided for @camHybridNote.
  ///
  /// In tr, this message translates to:
  /// **'Hibrit modda kamera algılamaları yalnızca bu ekranda gösterilir; sanal sensörlerin takipleriyle birleştirilmez.'**
  String get camHybridNote;

  /// No description provided for @modeHybridNote.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon değişmeden çalışır. Telefonun gerçek sensörleri ayrıca okunur ve GERÇEK etiketiyle gösterilir; sanal aracın hareketine karıştırılmaz.'**
  String get modeHybridNote;

  /// No description provided for @modeNoSimulation.
  ///
  /// In tr, this message translates to:
  /// **'Bu modda simülasyon kullanılmıyor. Senaryo ve sahne kontrolleri kapalı.'**
  String get modeNoSimulation;

  /// No description provided for @phoneLiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefon sensörleri (canlı)'**
  String get phoneLiveTitle;

  /// No description provided for @phoneAccel.
  ///
  /// In tr, this message translates to:
  /// **'İvmeölçer (cihaz eksenleri)'**
  String get phoneAccel;

  /// No description provided for @phoneGyro.
  ///
  /// In tr, this message translates to:
  /// **'Jiroskop (cihaz eksenleri)'**
  String get phoneGyro;

  /// No description provided for @phoneYawRate.
  ///
  /// In tr, this message translates to:
  /// **'Sapma hızı (düşey eksen)'**
  String get phoneYawRate;

  /// No description provided for @phoneGpsSpeed.
  ///
  /// In tr, this message translates to:
  /// **'GPS hızı'**
  String get phoneGpsSpeed;

  /// No description provided for @phoneGpsAccuracy.
  ///
  /// In tr, this message translates to:
  /// **'Konum doğruluğu'**
  String get phoneGpsAccuracy;

  /// No description provided for @phoneLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konum erişimi'**
  String get phoneLocation;

  /// No description provided for @phoneLocationGranted.
  ///
  /// In tr, this message translates to:
  /// **'İzin verildi'**
  String get phoneLocationGranted;

  /// No description provided for @phoneLocationDenied.
  ///
  /// In tr, this message translates to:
  /// **'İzin yok — GPS kullanılmıyor'**
  String get phoneLocationDenied;

  /// No description provided for @phoneLocationServiceOff.
  ///
  /// In tr, this message translates to:
  /// **'Konum servisi kapalı'**
  String get phoneLocationServiceOff;

  /// No description provided for @phoneLocationNotAsked.
  ///
  /// In tr, this message translates to:
  /// **'Oturum başlatılınca sorulacak'**
  String get phoneLocationNotAsked;

  /// No description provided for @phoneMountNote.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun ileri yönü kalibre edilmedi; ivme ve jiroskop değerleri cihaz eksenlerindedir. Kalibrasyon merkezinden ölçülebilir.'**
  String get phoneMountNote;

  /// No description provided for @vec3Value.
  ///
  /// In tr, this message translates to:
  /// **'x {x} · y {y} · z {z}'**
  String vec3Value(String x, String y, String z);

  /// No description provided for @radPerSec.
  ///
  /// In tr, this message translates to:
  /// **'{value} rad/s'**
  String radPerSec(String value);

  /// No description provided for @aboutProject.
  ///
  /// In tr, this message translates to:
  /// **'Proje'**
  String get aboutProject;

  /// No description provided for @aboutProjectBody.
  ///
  /// In tr, this message translates to:
  /// **'G-TECH, tüm araç türlerine uyarlanabilir akıllı kör nokta algılama ve risk uyarı sistemidir. Her araç için ayrı uygulama yerine ortak bir yazılım çekirdeği ve dinamik araç profilleri kullanır.'**
  String get aboutProjectBody;

  /// No description provided for @aboutTeam.
  ///
  /// In tr, this message translates to:
  /// **'Ekip'**
  String get aboutTeam;

  /// No description provided for @aboutVersion.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm'**
  String get aboutVersion;

  /// No description provided for @aboutPrinciples.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirme ilkeleri'**
  String get aboutPrinciples;

  /// No description provided for @aboutLicenses.
  ///
  /// In tr, this message translates to:
  /// **'Açık kaynak lisansları'**
  String get aboutLicenses;

  /// No description provided for @aboutLimitations.
  ///
  /// In tr, this message translates to:
  /// **'Sınırlamalar'**
  String get aboutLimitations;

  /// No description provided for @aboutLimitationsBody.
  ///
  /// In tr, this message translates to:
  /// **'Fren, gaz veya direksiyona müdahale etmez. Tek bir telefon kamerası bütün kör noktaları göremez. Monoküler görüntüden mesafe yalnızca tahmin edilir. Simülasyon sonuçları gerçek dünya performansını temsil etmez. UNECE R151/R159 gibi düzenlemelere uygunluk doğrulanmamıştır.'**
  String get aboutLimitationsBody;

  /// No description provided for @tstNote.
  ///
  /// In tr, this message translates to:
  /// **'Senaryolar arayüzsüz koşulur; ölçütler simülasyonun referans (gerçek durum) verisine karşı hesaplanır. Sonuçlar sentetik veriye aittir ve gerçek dünya başarımını göstermez. Koşular ayarlardaki güncel (deneysel) risk eşikleriyle yapılır.'**
  String get tstNote;

  /// No description provided for @tstRunAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü koş'**
  String get tstRunAll;

  /// No description provided for @tstRunOne.
  ///
  /// In tr, this message translates to:
  /// **'Senaryoyu koş'**
  String get tstRunOne;

  /// No description provided for @tstProgress.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} · {name}'**
  String tstProgress(String done, String name, String total);

  /// No description provided for @tstProfileOwn.
  ///
  /// In tr, this message translates to:
  /// **'Senaryonun aracı'**
  String get tstProfileOwn;

  /// No description provided for @tstProfileActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin profil'**
  String get tstProfileActive;

  /// No description provided for @tstPassed.
  ///
  /// In tr, this message translates to:
  /// **'Geçti'**
  String get tstPassed;

  /// No description provided for @tstFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaldı'**
  String get tstFailed;

  /// No description provided for @tstNoExpectation.
  ///
  /// In tr, this message translates to:
  /// **'Beklenti yok'**
  String get tstNoExpectation;

  /// No description provided for @tstNotRun.
  ///
  /// In tr, this message translates to:
  /// **'Henüz koşulmadı'**
  String get tstNotRun;

  /// No description provided for @tstRunError.
  ///
  /// In tr, this message translates to:
  /// **'Koşulamadı: {error}'**
  String tstRunError(String error);

  /// No description provided for @tstBatchDone.
  ///
  /// In tr, this message translates to:
  /// **'{count} senaryo koşuldu'**
  String tstBatchDone(String count);

  /// No description provided for @tstLastRun.
  ///
  /// In tr, this message translates to:
  /// **'Son koşu'**
  String get tstLastRun;

  /// No description provided for @tstProfile.
  ///
  /// In tr, this message translates to:
  /// **'Araç profili'**
  String get tstProfile;

  /// No description provided for @tstPrecision.
  ///
  /// In tr, this message translates to:
  /// **'Kesinlik'**
  String get tstPrecision;

  /// No description provided for @tstRecall.
  ///
  /// In tr, this message translates to:
  /// **'Duyarlılık'**
  String get tstRecall;

  /// No description provided for @tstF1.
  ///
  /// In tr, this message translates to:
  /// **'F1'**
  String get tstF1;

  /// No description provided for @tstCounts.
  ///
  /// In tr, this message translates to:
  /// **'Doğru / yanlış / kaçan'**
  String get tstCounts;

  /// No description provided for @tstPositionMae.
  ///
  /// In tr, this message translates to:
  /// **'Konum hatası (ortalama)'**
  String get tstPositionMae;

  /// No description provided for @tstVelocityMae.
  ///
  /// In tr, this message translates to:
  /// **'Hız hatası (ortalama)'**
  String get tstVelocityMae;

  /// No description provided for @tstFirstHazard.
  ///
  /// In tr, this message translates to:
  /// **'İlk tehlike uyarısı'**
  String get tstFirstHazard;

  /// No description provided for @tstReferenceHazard.
  ///
  /// In tr, this message translates to:
  /// **'Referans tehlike anı'**
  String get tstReferenceHazard;

  /// No description provided for @tstAlertDelay.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı gecikmesi'**
  String get tstAlertDelay;

  /// No description provided for @tstFalseAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış alarm oranı'**
  String get tstFalseAlarm;

  /// No description provided for @tstIdSwitches.
  ///
  /// In tr, this message translates to:
  /// **'Kimlik değişimi'**
  String get tstIdSwitches;

  /// No description provided for @tstMaxLevels.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek seviyeler'**
  String get tstMaxLevels;

  /// No description provided for @tstCompute.
  ///
  /// In tr, this message translates to:
  /// **'İşlem süresi'**
  String get tstCompute;

  /// No description provided for @tstSeed.
  ///
  /// In tr, this message translates to:
  /// **'Tohum'**
  String get tstSeed;

  /// No description provided for @tstFailExpectedHazard.
  ///
  /// In tr, this message translates to:
  /// **'Beklenen tehlike uyarısı verilmedi'**
  String get tstFailExpectedHazard;

  /// No description provided for @tstFailUnexpectedHazard.
  ///
  /// In tr, this message translates to:
  /// **'Beklenmeyen tehlike uyarısı verildi'**
  String get tstFailUnexpectedHazard;

  /// No description provided for @tstFailExpectedSide.
  ///
  /// In tr, this message translates to:
  /// **'Beklenen tarafta uyarı verilmedi'**
  String get tstFailExpectedSide;

  /// No description provided for @tstFailExpectedFault.
  ///
  /// In tr, this message translates to:
  /// **'Beklenen sensör arızası bildirilmedi'**
  String get tstFailExpectedFault;

  /// No description provided for @tstExportCsv.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçları CSV dışa aktar'**
  String get tstExportCsv;

  /// No description provided for @tstExportJson.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçları JSON dışa aktar'**
  String get tstExportJson;

  /// No description provided for @tstClear.
  ///
  /// In tr, this message translates to:
  /// **'Test sonuçlarını sil'**
  String get tstClear;

  /// No description provided for @tstClearConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Saklanan bütün test sonuçları silinecek.'**
  String get tstClearConfirm;

  /// No description provided for @statTestsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo testleri'**
  String get statTestsTitle;

  /// No description provided for @statNoTests.
  ///
  /// In tr, this message translates to:
  /// **'Henüz test koşulmadı. Ölçütler yalnızca test merkezinde koşulan senaryolardan hesaplanır.'**
  String get statNoTests;

  /// No description provided for @statOpenTests.
  ///
  /// In tr, this message translates to:
  /// **'Test merkezini aç'**
  String get statOpenTests;

  /// No description provided for @statLatestNote.
  ///
  /// In tr, this message translates to:
  /// **'Sayılar, her senaryo ve araç çifti için en yeni koşudan hesaplanır ({cases} durum; saklanan toplam {runs} koşu).'**
  String statLatestNote(String cases, String runs);

  /// No description provided for @statMeanPositionMae.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama konum hatası'**
  String get statMeanPositionMae;

  /// No description provided for @statMeanVelocityMae.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama hız hatası'**
  String get statMeanVelocityMae;

  /// No description provided for @statMeanDelay.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama uyarı gecikmesi'**
  String get statMeanDelay;

  /// No description provided for @statMeanFalseAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama yanlış alarm oranı'**
  String get statMeanFalseAlarm;

  /// No description provided for @statPerScenario.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo başına kesinlik ve duyarlılık'**
  String get statPerScenario;

  /// No description provided for @statAlertsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı geçmişi'**
  String get statAlertsTitle;

  /// No description provided for @statLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye'**
  String get statLevel;

  /// No description provided for @statTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get statTotal;

  /// No description provided for @statNoAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı kaydı yok.'**
  String get statNoAlerts;

  /// No description provided for @statSessionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oturumlar'**
  String get statSessionsTitle;

  /// No description provided for @statSessionCount.
  ///
  /// In tr, this message translates to:
  /// **'Oturum sayısı'**
  String get statSessionCount;

  /// No description provided for @statTotalDuration.
  ///
  /// In tr, this message translates to:
  /// **'Toplam süre'**
  String get statTotalDuration;

  /// No description provided for @statRealOrHybrid.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek / hibrit'**
  String get statRealOrHybrid;

  /// No description provided for @statSimulation.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon'**
  String get statSimulation;

  /// No description provided for @statRealTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek veri doğruluğu'**
  String get statRealTitle;

  /// No description provided for @statRealNote.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek sensör verisi için doğrulanmış referans bulunmadığından kesinlik, duyarlılık veya başarı oranı hesaplanmaz. Bu ekrandaki gerçek veri sayıları yalnızca kayıt sayımıdır.'**
  String get statRealNote;

  /// No description provided for @hlthDatabase.
  ///
  /// In tr, this message translates to:
  /// **'Veri tabanı'**
  String get hlthDatabase;

  /// No description provided for @hlthDbOk.
  ///
  /// In tr, this message translates to:
  /// **'Çalışıyor'**
  String get hlthDbOk;

  /// No description provided for @hlthDbMemory.
  ///
  /// In tr, this message translates to:
  /// **'Açılamadı — veriler yalnızca bellekte tutuluyor ve uygulama kapanınca kaybolur'**
  String get hlthDbMemory;

  /// No description provided for @hlthState.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get hlthState;

  /// No description provided for @hlthLoop.
  ///
  /// In tr, this message translates to:
  /// **'Algılama döngüsü'**
  String get hlthLoop;

  /// No description provided for @hlthTickRate.
  ///
  /// In tr, this message translates to:
  /// **'Döngü hızı'**
  String get hlthTickRate;

  /// No description provided for @hlthPipelineTime.
  ///
  /// In tr, this message translates to:
  /// **'Hat işlem süresi (son döngü)'**
  String get hlthPipelineTime;

  /// No description provided for @hlthSessionTime.
  ///
  /// In tr, this message translates to:
  /// **'Oturum zamanı'**
  String get hlthSessionTime;

  /// No description provided for @hlthSensors.
  ///
  /// In tr, this message translates to:
  /// **'Sensörler'**
  String get hlthSensors;

  /// No description provided for @hlthSensorTotal.
  ///
  /// In tr, this message translates to:
  /// **'Tanımlı sensör'**
  String get hlthSensorTotal;

  /// No description provided for @hlthSensorActive.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get hlthSensorActive;

  /// No description provided for @hlthSensorStale.
  ///
  /// In tr, this message translates to:
  /// **'Verisi gecikmiş'**
  String get hlthSensorStale;

  /// No description provided for @hlthSensorFault.
  ///
  /// In tr, this message translates to:
  /// **'Arızalı'**
  String get hlthSensorFault;

  /// No description provided for @hlthSensorOther.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı veya bağlanıyor'**
  String get hlthSensorOther;

  /// No description provided for @hlthNoSession.
  ///
  /// In tr, this message translates to:
  /// **'Oturum henüz ilerlemedi; sensör durumu bilinmiyor.'**
  String get hlthNoSession;

  /// No description provided for @hlthFaultList.
  ///
  /// In tr, this message translates to:
  /// **'Arızalı: {list}'**
  String hlthFaultList(String list);

  /// No description provided for @hlthRecords.
  ///
  /// In tr, this message translates to:
  /// **'Saklanan kayıtlar'**
  String get hlthRecords;

  /// No description provided for @hlthAlertCount.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı'**
  String get hlthAlertCount;

  /// No description provided for @hlthSessionCount.
  ///
  /// In tr, this message translates to:
  /// **'Oturum'**
  String get hlthSessionCount;

  /// No description provided for @hlthFrameCount.
  ///
  /// In tr, this message translates to:
  /// **'Sensör çerçevesi'**
  String get hlthFrameCount;

  /// No description provided for @hlthTestCount.
  ///
  /// In tr, this message translates to:
  /// **'Test sonucu'**
  String get hlthTestCount;

  /// No description provided for @hlthLogs.
  ///
  /// In tr, this message translates to:
  /// **'Olay günlüğü'**
  String get hlthLogs;

  /// No description provided for @hlthNoLogs.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kaydı yok.'**
  String get hlthNoLogs;

  /// No description provided for @hlthClearLogs.
  ///
  /// In tr, this message translates to:
  /// **'Günlüğü temizle'**
  String get hlthClearLogs;

  /// No description provided for @hlthRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get hlthRefresh;

  /// No description provided for @layNote.
  ///
  /// In tr, this message translates to:
  /// **'Sensörü çizimde sürükleyerek taşıyın veya aşağıdaki denetimlerle düzenleyin. Çizimde +X (ileri) yukarı, +Y (sol) soldadır.'**
  String get layNote;

  /// No description provided for @layBuiltIn.
  ///
  /// In tr, this message translates to:
  /// **'Hazır profillerin yerleşimi değiştirilemez. Düzenlemek için bir kopya oluşturun.'**
  String get layBuiltIn;

  /// No description provided for @layMakeCopy.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlenebilir kopya oluştur'**
  String get layMakeCopy;

  /// No description provided for @layAdd.
  ///
  /// In tr, this message translates to:
  /// **'Sensör ekle'**
  String get layAdd;

  /// No description provided for @layResetAuto.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik yerleşime dön'**
  String get layResetAuto;

  /// No description provided for @layResetConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Elle yapılan bütün yerleşim değişiklikleri silinecek ve sensörler araç ölçülerinden yeniden türetilecek.'**
  String get layResetConfirm;

  /// No description provided for @layAuto.
  ///
  /// In tr, this message translates to:
  /// **'Yerleşim araç ölçülerinden otomatik türetiliyor'**
  String get layAuto;

  /// No description provided for @layManual.
  ///
  /// In tr, this message translates to:
  /// **'Yerleşim elle düzenlendi'**
  String get layManual;

  /// No description provided for @layUnsaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmemiş değişiklik var'**
  String get layUnsaved;

  /// No description provided for @layNoSelection.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemek için bir sensör seçin.'**
  String get layNoSelection;

  /// No description provided for @layName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get layName;

  /// No description provided for @layPosX.
  ///
  /// In tr, this message translates to:
  /// **'Boyuna konum (X, ileri +)'**
  String get layPosX;

  /// No description provided for @layPosY.
  ///
  /// In tr, this message translates to:
  /// **'Yanal konum (Y, sol +)'**
  String get layPosY;

  /// No description provided for @layHeight.
  ///
  /// In tr, this message translates to:
  /// **'Yerden yükseklik'**
  String get layHeight;

  /// No description provided for @layYaw.
  ///
  /// In tr, this message translates to:
  /// **'Bakış yönü (0° ileri, sola +)'**
  String get layYaw;

  /// No description provided for @layFov.
  ///
  /// In tr, this message translates to:
  /// **'Görüş açısı'**
  String get layFov;

  /// No description provided for @layMaxRange.
  ///
  /// In tr, this message translates to:
  /// **'En büyük menzil'**
  String get layMaxRange;

  /// No description provided for @layEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get layEnabled;

  /// No description provided for @layNewName.
  ///
  /// In tr, this message translates to:
  /// **'{type} {n}'**
  String layNewName(String n, String type);

  /// No description provided for @layCoverage.
  ///
  /// In tr, this message translates to:
  /// **'Bölge kapsaması'**
  String get layCoverage;

  /// No description provided for @layCoverageNote.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca geometrik hesaptır: sensörün konumu, yönü, görüş açısı ve menzili kullanılır. Gövdenin veya treylerin görüşü kapatması ve gerçek algılama başarımı dahil değildir.'**
  String get layCoverageNote;

  /// No description provided for @layZoneLabel.
  ///
  /// In tr, this message translates to:
  /// **'{kind} · {side}'**
  String layZoneLabel(String kind, String side);

  /// No description provided for @layErrDuplicate.
  ///
  /// In tr, this message translates to:
  /// **'{name}: sensör kimliği yineleniyor'**
  String layErrDuplicate(String name);

  /// No description provided for @layErrName.
  ///
  /// In tr, this message translates to:
  /// **'Adı boş olan sensör var'**
  String get layErrName;

  /// No description provided for @layErrNumber.
  ///
  /// In tr, this message translates to:
  /// **'{name}: geçersiz sayı'**
  String layErrNumber(String name);

  /// No description provided for @layErrOutside.
  ///
  /// In tr, this message translates to:
  /// **'{name}: araç gövdesinin dışında'**
  String layErrOutside(String name);

  /// No description provided for @layErrHeight.
  ///
  /// In tr, this message translates to:
  /// **'{name}: yükseklik araç yüksekliğini aşıyor'**
  String layErrHeight(String name);

  /// No description provided for @layErrFov.
  ///
  /// In tr, this message translates to:
  /// **'{name}: görüş açısı 0–360° aralığında olmalı'**
  String layErrFov(String name);

  /// No description provided for @layErrRange.
  ///
  /// In tr, this message translates to:
  /// **'{name}: menzil değerleri tutarsız'**
  String layErrRange(String name);

  /// No description provided for @layErrRate.
  ///
  /// In tr, this message translates to:
  /// **'{name}: ölçüm sıklığı sıfırdan büyük olmalı'**
  String layErrRate(String name);

  /// No description provided for @calNote.
  ///
  /// In tr, this message translates to:
  /// **'Kalibrasyon değerleri yalnızca bu adımlar yapıldığında dolar; yapılmayan değer \"kalibre edilmedi\" olarak kalır. Yordamlar gerçek bir araçta doğrulanmamıştır.'**
  String get calNote;

  /// No description provided for @calMountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefon montajı'**
  String get calMountTitle;

  /// No description provided for @calStationary.
  ///
  /// In tr, this message translates to:
  /// **'Dururken kalibre et'**
  String get calStationary;

  /// No description provided for @calStationaryHint.
  ///
  /// In tr, this message translates to:
  /// **'Araç dururken ve telefon tutucusunda sabitken başlatın. 3 saniye boyunca telefona dokunmayın. Eğim ve jiroskop sapması ölçülür.'**
  String get calStationaryHint;

  /// No description provided for @calForward.
  ///
  /// In tr, this message translates to:
  /// **'İleri yönü öğren'**
  String get calForward;

  /// No description provided for @calForwardHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir yolcu, araç düz bir hatta sabit biçimde hızlanırken başlatsın. 3 saniyelik ortalama ivmenin yönü \"ileri\" kabul edilir. Sürücü sürüş sırasında telefonu kullanmamalıdır.'**
  String get calForwardHint;

  /// No description provided for @calCapturing.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülüyor…'**
  String get calCapturing;

  /// No description provided for @calStatus.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get calStatus;

  /// No description provided for @calTilt.
  ///
  /// In tr, this message translates to:
  /// **'Ekranın düşeyle açısı'**
  String get calTilt;

  /// No description provided for @calRoll.
  ///
  /// In tr, this message translates to:
  /// **'Yana yatış'**
  String get calRoll;

  /// No description provided for @calGravity.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülen yer çekimi'**
  String get calGravity;

  /// No description provided for @calGyroBias.
  ///
  /// In tr, this message translates to:
  /// **'Jiroskop sapması'**
  String get calGyroBias;

  /// No description provided for @calForwardState.
  ///
  /// In tr, this message translates to:
  /// **'İleri yön'**
  String get calForwardState;

  /// No description provided for @calForwardKnown.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüldü'**
  String get calForwardKnown;

  /// No description provided for @calForwardUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülmedi — boyuna / yanal ivme hesaplanmaz'**
  String get calForwardUnknown;

  /// No description provided for @calMeasuredAt.
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm zamanı'**
  String get calMeasuredAt;

  /// No description provided for @calDegPerSec.
  ///
  /// In tr, this message translates to:
  /// **'{value} °/s'**
  String calDegPerSec(String value);

  /// No description provided for @calAccelValue.
  ///
  /// In tr, this message translates to:
  /// **'{value} m/s²'**
  String calAccelValue(String value);

  /// No description provided for @calResetMount.
  ///
  /// In tr, this message translates to:
  /// **'Montaj kalibrasyonunu sil'**
  String get calResetMount;

  /// No description provided for @calFailNoSamples.
  ///
  /// In tr, this message translates to:
  /// **'Yeterli sensör verisi gelmedi. Cihazda ivmeölçer ve jiroskop olmalı.'**
  String get calFailNoSamples;

  /// No description provided for @calFailMoving.
  ///
  /// In tr, this message translates to:
  /// **'Telefon ölçüm sırasında hareket etti. Sabitleyip yeniden deneyin.'**
  String get calFailMoving;

  /// No description provided for @calFailGravity.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülen yer çekimi beklenen aralıkta değil; ivmeölçer güvenilir görünmüyor.'**
  String get calFailGravity;

  /// No description provided for @calFailWeak.
  ///
  /// In tr, this message translates to:
  /// **'Yatay ivme çok zayıf. Araç belirgin biçimde hızlanırken deneyin.'**
  String get calFailWeak;

  /// No description provided for @calDone.
  ///
  /// In tr, this message translates to:
  /// **'Kalibrasyon kaydedildi'**
  String get calDone;

  /// No description provided for @calCameraTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kamera konumu'**
  String get calCameraTitle;

  /// No description provided for @calCameraHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefon kamerasının araç üzerindeki yerini ölçerek girin. Girilmezse varsayım kullanılır: aracın arkasında, ortada, geriye bakıyor.'**
  String get calCameraHint;

  /// No description provided for @calAssumed.
  ///
  /// In tr, this message translates to:
  /// **'VARSAYIM'**
  String get calAssumed;

  /// No description provided for @calUserEntered.
  ///
  /// In tr, this message translates to:
  /// **'KULLANICI GİRDİ'**
  String get calUserEntered;

  /// No description provided for @calCameraFov.
  ///
  /// In tr, this message translates to:
  /// **'Yatay görüş açısı'**
  String get calCameraFov;

  /// No description provided for @calCameraSave.
  ///
  /// In tr, this message translates to:
  /// **'Kamera konumunu kaydet'**
  String get calCameraSave;

  /// No description provided for @calCameraReset.
  ///
  /// In tr, this message translates to:
  /// **'Varsayıma dön'**
  String get calCameraReset;

  /// No description provided for @phoneLongAccel.
  ///
  /// In tr, this message translates to:
  /// **'Boyuna ivme (ileri +)'**
  String get phoneLongAccel;

  /// No description provided for @phoneLatAccel.
  ///
  /// In tr, this message translates to:
  /// **'Yanal ivme (sol +)'**
  String get phoneLatAccel;

  /// No description provided for @phoneNeedsForward.
  ///
  /// In tr, this message translates to:
  /// **'ileri yön kalibre edilmedi'**
  String get phoneNeedsForward;

  /// No description provided for @mntDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bu öneriler araç profilindeki ölçülerden türetilen ÖRNEK yerleşimdir. Belirli bir araç veya ürün için doğrulanmış montaj talimatı değildir; gerçek sensörlerin başarımı ve yasal uygunluk sınanmamıştır. Montaj, aracın ve sensörün üretici talimatlarına göre yetkin bir kişi tarafından yapılmalıdır.'**
  String get mntDisclaimer;

  /// No description provided for @mntFor.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {type}'**
  String mntFor(String name, String type);

  /// No description provided for @mntLayoutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen yerleşim'**
  String get mntLayoutTitle;

  /// No description provided for @mntOpenEditor.
  ///
  /// In tr, this message translates to:
  /// **'Yerleşim düzenleyicisini aç'**
  String get mntOpenEditor;

  /// No description provided for @mntSensorsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sensör başına montaj'**
  String get mntSensorsTitle;

  /// No description provided for @mntPosition.
  ///
  /// In tr, this message translates to:
  /// **'Konum'**
  String get mntPosition;

  /// No description provided for @mntFromRear.
  ///
  /// In tr, this message translates to:
  /// **'arka uçtan {d} m ileride'**
  String mntFromRear(String d);

  /// No description provided for @mntBehindRear.
  ///
  /// In tr, this message translates to:
  /// **'arka ucun {d} m gerisinde'**
  String mntBehindRear(String d);

  /// No description provided for @mntFromFront.
  ///
  /// In tr, this message translates to:
  /// **'ön uçtan {d} m geride'**
  String mntFromFront(String d);

  /// No description provided for @mntAheadFront.
  ///
  /// In tr, this message translates to:
  /// **'ön ucun {d} m ilerisinde'**
  String mntAheadFront(String d);

  /// No description provided for @mntAtRearEnd.
  ///
  /// In tr, this message translates to:
  /// **'arka uçta'**
  String get mntAtRearEnd;

  /// No description provided for @mntAtFrontEnd.
  ///
  /// In tr, this message translates to:
  /// **'ön uçta'**
  String get mntAtFrontEnd;

  /// No description provided for @mntLateral.
  ///
  /// In tr, this message translates to:
  /// **'Yanal'**
  String get mntLateral;

  /// No description provided for @mntCenter.
  ///
  /// In tr, this message translates to:
  /// **'orta eksende'**
  String get mntCenter;

  /// No description provided for @mntLeftOfCenter.
  ///
  /// In tr, this message translates to:
  /// **'orta eksenin {d} m solunda'**
  String mntLeftOfCenter(String d);

  /// No description provided for @mntRightOfCenter.
  ///
  /// In tr, this message translates to:
  /// **'orta eksenin {d} m sağında'**
  String mntRightOfCenter(String d);

  /// No description provided for @mntOutside.
  ///
  /// In tr, this message translates to:
  /// **'gövde kenarının {d} m dışında (ayna veya braket)'**
  String mntOutside(String d);

  /// No description provided for @mntHeight.
  ///
  /// In tr, this message translates to:
  /// **'Yerden yükseklik'**
  String get mntHeight;

  /// No description provided for @mntFacing.
  ///
  /// In tr, this message translates to:
  /// **'Bakış yönü'**
  String get mntFacing;

  /// No description provided for @mntFacingValue.
  ///
  /// In tr, this message translates to:
  /// **'{dir} ({deg}°)'**
  String mntFacingValue(String deg, String dir);

  /// No description provided for @mntDirForward.
  ///
  /// In tr, this message translates to:
  /// **'ileri'**
  String get mntDirForward;

  /// No description provided for @mntDirForwardLeft.
  ///
  /// In tr, this message translates to:
  /// **'sol ileri'**
  String get mntDirForwardLeft;

  /// No description provided for @mntDirLeft.
  ///
  /// In tr, this message translates to:
  /// **'sola'**
  String get mntDirLeft;

  /// No description provided for @mntDirRearLeft.
  ///
  /// In tr, this message translates to:
  /// **'sol geri'**
  String get mntDirRearLeft;

  /// No description provided for @mntDirRear.
  ///
  /// In tr, this message translates to:
  /// **'geri'**
  String get mntDirRear;

  /// No description provided for @mntDirRearRight.
  ///
  /// In tr, this message translates to:
  /// **'sağ geri'**
  String get mntDirRearRight;

  /// No description provided for @mntDirRight.
  ///
  /// In tr, this message translates to:
  /// **'sağa'**
  String get mntDirRight;

  /// No description provided for @mntDirForwardRight.
  ///
  /// In tr, this message translates to:
  /// **'sağ ileri'**
  String get mntDirForwardRight;

  /// No description provided for @mntFovRange.
  ///
  /// In tr, this message translates to:
  /// **'Görüş açısı / menzil'**
  String get mntFovRange;

  /// No description provided for @mntFovRangeValue.
  ///
  /// In tr, this message translates to:
  /// **'{fov}° / {range} m'**
  String mntFovRangeValue(String fov, String range);

  /// No description provided for @mntCovers.
  ///
  /// In tr, this message translates to:
  /// **'Gördüğü bölgeler'**
  String get mntCovers;

  /// No description provided for @mntCoversNone.
  ///
  /// In tr, this message translates to:
  /// **'tek başına hiçbir bölgeyi anlamlı ölçüde görmüyor'**
  String get mntCoversNone;

  /// No description provided for @mntZoneRatio.
  ///
  /// In tr, this message translates to:
  /// **'{zone} {percent}'**
  String mntZoneRatio(String percent, String zone);

  /// No description provided for @mntCoverageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen yerleşimin bölge kapsaması'**
  String get mntCoverageTitle;

  /// No description provided for @mntTypeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sensör türüne göre genel yönergeler'**
  String get mntTypeTitle;

  /// No description provided for @mntRadarTips.
  ///
  /// In tr, this message translates to:
  /// **'Radarın önünde metal parça, plaka veya metalik boya katmanı olmamalıdır; plastik tampon arkasına takılabilir. Sensör ekseni yere paralel olmalı, titreşmeyecek biçimde sabitlenmelidir. Aynı frekanstaki iki radar birbirine doğru bakmamalıdır.'**
  String get mntRadarTips;

  /// No description provided for @mntUltrasonicTips.
  ///
  /// In tr, this message translates to:
  /// **'Ultrasonik sensörün yüzeyi açıkta kalmalı; çamur, kar ve boya ölçümü bozar. Yere çok yakın montaj zemini engel gibi gösterebilir. Komşu sensörler birbirinin yankısını almayacak aralıkta olmalıdır.'**
  String get mntUltrasonicTips;

  /// No description provided for @mntLidarTips.
  ///
  /// In tr, this message translates to:
  /// **'LiDAR\'ın görüş alanında gövde parçası olmamalı; pencere temiz tutulmalıdır. Yağmur, sis ve toz menzili düşürür. Göz güvenliği sınıfı ve montaj yüksekliği üretici belgesinden doğrulanmalıdır.'**
  String get mntLidarTips;

  /// No description provided for @mntCameraTips.
  ///
  /// In tr, this message translates to:
  /// **'Kamera merceği temiz olmalı, güneşe doğrudan bakmamalı ve titreşmemelidir. Kamera yön ve sınıf verir; mesafeyi ölçmez. Gece ve ters ışıkta başarım düşer. Görüntü kaydı veya paylaşımı ilgili gizlilik kurallarına tabidir.'**
  String get mntCameraTips;

  /// No description provided for @mntPhoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun yerleştirilmesi'**
  String get mntPhoneTitle;

  /// No description provided for @mntPhoneTips.
  ///
  /// In tr, this message translates to:
  /// **'Telefon sağlam bir tutucuya, sürücünün yol görüşünü ve hava yastığı açılma alanlarını kapatmayacak biçimde takılmalıdır. Tutucu takıldıktan sonra kalibrasyon merkezinde durağan ölçüm yapılmalı; telefon yerinden oynarsa yinelenmelidir. Tek bir telefon kamerası yalnızca baktığı yönü görür; bütün kör noktaları kapsayamaz. Sürücü sürüş sırasında telefonu kullanmamalıdır.'**
  String get mntPhoneTips;

  /// No description provided for @mntSafetyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik ve sınırlar'**
  String get mntSafetyTitle;

  /// No description provided for @mntSafety1.
  ///
  /// In tr, this message translates to:
  /// **'Bu uygulama fren, gaz veya direksiyona müdahale etmez; uyarıları sürücünün aynaları ve doğrudan bakışıyla yaptığı denetimin yerini tutmaz.'**
  String get mntSafety1;

  /// No description provided for @mntSafety2.
  ///
  /// In tr, this message translates to:
  /// **'Aracın elektrik sistemine yapılan bağlantılar sigortalı olmalı ve aracın kendi güvenlik sistemlerinin kablolarına dokunulmamalıdır.'**
  String get mntSafety2;

  /// No description provided for @mntSafety3.
  ///
  /// In tr, this message translates to:
  /// **'Gövdeye delik açmak veya parça eklemek aracın garantisini, muayene uygunluğunu ve sigortasını etkileyebilir; önce ilgili kurallar öğrenilmelidir.'**
  String get mntSafety3;

  /// No description provided for @mntSafety4.
  ///
  /// In tr, this message translates to:
  /// **'Harici sensör donanımı (DENEYAP / ESP32) bağlantısı bu sürümde yalnızca yazılım arayüzü ve sahte (yazılımsal) düğüm olarak vardır; gerçek donanımla denenmemiştir.'**
  String get mntSafety4;

  /// No description provided for @titleHardware.
  ///
  /// In tr, this message translates to:
  /// **'Harici donanım'**
  String get titleHardware;

  /// No description provided for @hwDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bu sürümde gerçek bir donanım bağlantısı YOKTUR. DENEYAP Kart / ESP32 için satır protokolü ve yazılım arayüzü hazırdır; BLE, Wi-Fi veya USB taşıma katmanı yazılmamış ve hiçbir gerçek kartla denenmemiştir.'**
  String get hwDisclaimer;

  /// No description provided for @hwMockTag.
  ///
  /// In tr, this message translates to:
  /// **'SAHTE DONANIM'**
  String get hwMockTag;

  /// No description provided for @hwMockSwitch.
  ///
  /// In tr, this message translates to:
  /// **'Sahte donanım düğümü'**
  String get hwMockSwitch;

  /// No description provided for @hwMockSwitchHint.
  ///
  /// In tr, this message translates to:
  /// **'Simülasyon çerçeveleri satır protokolünden geçirilerek alınır. Veri sentetik kalır.'**
  String get hwMockSwitchHint;

  /// No description provided for @hwFaultSwitch.
  ///
  /// In tr, this message translates to:
  /// **'Hat hatası üret'**
  String get hwFaultSwitch;

  /// No description provided for @hwFaultSwitchHint.
  ///
  /// In tr, this message translates to:
  /// **'Satırların yaklaşık %5\'i kasıtlı olarak bozulur, kaybolur veya yinelenir.'**
  String get hwFaultSwitchHint;

  /// No description provided for @hwNeedsSim.
  ///
  /// In tr, this message translates to:
  /// **'Sahte düğüm yalnızca simülasyon kullanan modlarda (tam simülasyon, hibrit) çalışır.'**
  String get hwNeedsSim;

  /// No description provided for @hwStatus.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı durumu'**
  String get hwStatus;

  /// No description provided for @hwNotActive.
  ///
  /// In tr, this message translates to:
  /// **'Harici donanım bağlantısı kullanılmıyor.'**
  String get hwNotActive;

  /// No description provided for @hwConnected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı'**
  String get hwConnected;

  /// No description provided for @hwDisconnected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı değil'**
  String get hwDisconnected;

  /// No description provided for @hwWaitingHello.
  ///
  /// In tr, this message translates to:
  /// **'El sıkışma bekleniyor'**
  String get hwWaitingHello;

  /// No description provided for @hwTransport.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma'**
  String get hwTransport;

  /// No description provided for @hwNode.
  ///
  /// In tr, this message translates to:
  /// **'Düğüm'**
  String get hwNode;

  /// No description provided for @hwFirmware.
  ///
  /// In tr, this message translates to:
  /// **'Yazılım sürümü'**
  String get hwFirmware;

  /// No description provided for @hwProtocol.
  ///
  /// In tr, this message translates to:
  /// **'Protokol'**
  String get hwProtocol;

  /// No description provided for @hwClockOffset.
  ///
  /// In tr, this message translates to:
  /// **'Saat kayması'**
  String get hwClockOffset;

  /// No description provided for @hwAnnounced.
  ///
  /// In tr, this message translates to:
  /// **'Bildirilen sensör'**
  String get hwAnnounced;

  /// No description provided for @hwLines.
  ///
  /// In tr, this message translates to:
  /// **'Alınan satır'**
  String get hwLines;

  /// No description provided for @hwAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Kabul edilen çerçeve'**
  String get hwAccepted;

  /// No description provided for @hwRejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedilen satır'**
  String get hwRejected;

  /// No description provided for @hwLost.
  ///
  /// In tr, this message translates to:
  /// **'Kayıp çerçeve (sıra boşluğu)'**
  String get hwLost;

  /// No description provided for @hwLastError.
  ///
  /// In tr, this message translates to:
  /// **'Son hata'**
  String get hwLastError;

  /// No description provided for @hwNoError.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get hwNoError;

  /// No description provided for @hwRejectReasons.
  ///
  /// In tr, this message translates to:
  /// **'Ret nedenleri'**
  String get hwRejectReasons;

  /// No description provided for @hwErrMalformed.
  ///
  /// In tr, this message translates to:
  /// **'Biçim hatalı'**
  String get hwErrMalformed;

  /// No description provided for @hwErrTooLong.
  ///
  /// In tr, this message translates to:
  /// **'Satır çok uzun'**
  String get hwErrTooLong;

  /// No description provided for @hwErrChecksum.
  ///
  /// In tr, this message translates to:
  /// **'Sağlama toplamı tutmuyor'**
  String get hwErrChecksum;

  /// No description provided for @hwErrVersion.
  ///
  /// In tr, this message translates to:
  /// **'Protokol sürümü desteklenmiyor'**
  String get hwErrVersion;

  /// No description provided for @hwErrType.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen satır türü'**
  String get hwErrType;

  /// No description provided for @hwErrPayload.
  ///
  /// In tr, this message translates to:
  /// **'İçerik bozuk veya eksik'**
  String get hwErrPayload;

  /// No description provided for @hwErrNoHandshake.
  ///
  /// In tr, this message translates to:
  /// **'El sıkışmadan önce çerçeve'**
  String get hwErrNoHandshake;

  /// No description provided for @hwErrUnknownSensor.
  ///
  /// In tr, this message translates to:
  /// **'Profilde olmayan sensör'**
  String get hwErrUnknownSensor;

  /// No description provided for @hwErrTypeMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Sensör türü uyuşmuyor'**
  String get hwErrTypeMismatch;

  /// No description provided for @hwErrOutOfOrder.
  ///
  /// In tr, this message translates to:
  /// **'Sıra dışı veya yinelenen'**
  String get hwErrOutOfOrder;

  /// No description provided for @hwErrTimestamp.
  ///
  /// In tr, this message translates to:
  /// **'Zaman damgası geçersiz'**
  String get hwErrTimestamp;

  /// No description provided for @hwProtocolTitle.
  ///
  /// In tr, this message translates to:
  /// **'Protokol özeti'**
  String get hwProtocolTitle;

  /// No description provided for @hwProtocolBody.
  ///
  /// In tr, this message translates to:
  /// **'Her satır: \$GT1,<tür>,<JSON>*HH. Tür H el sıkışma, F sensör çerçevesidir. HH, \$ ile * arasındaki baytların XOR sağlama toplamıdır. Birimler SI\'dır. Sensör konumları karttan gelmez; araç profilindeki yerleşim kullanılır. Ayrıntı: docs/SENSOR_PROTOCOL.md.'**
  String get hwProtocolBody;

  /// No description provided for @hwStartHint.
  ///
  /// In tr, this message translates to:
  /// **'Sayaçlar oturum başlatılınca ilerler.'**
  String get hwStartHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
