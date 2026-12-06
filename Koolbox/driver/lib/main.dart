import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:country_code_picker/country_code_picker.dart';
import 'package:driver/app/modules/splash_screen/views/splash_screen_view.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/global_controller.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:driver/utils/notification_service.dart';
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:cloud_functions/cloud_functions.dart";
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:driver/firebase_options.dart';
import 'package:driver/services/localization_service.dart';
import 'package:driver/themes/styles.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/preferences.dart';
import 'package:provider/provider.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (_) {
    // Native SDK already initialized via google-services.json — use existing instance
  }

  // ============================================================
  // EMULATOR MODE: pass --dart-define=USE_EMULATORS=true
  // ============================================================
  const useEmulators =
      bool.fromEnvironment('USE_EMULATORS', defaultValue: false);
  if (useEmulators) {
    const String host =
        String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');
    const int authPort = 9099;
    const int firestorePort = 8180;
    const int functionsPort = 5001;
    const int storagePort = 9199;
    debugPrint('KOOLBOX EMULATOR MODE: $host');
    try {
      await FirebaseAuth.instance.useAuthEmulator(host, authPort);
      FirebaseFirestore.instance.useFirestoreEmulator(host, firestorePort);
      FirebaseFunctions.instanceFor(region: 'us-central1')
          .useFunctionsEmulator(host, functionsPort);
      FirebaseStorage.instance.useStorageEmulator(host, storagePort);
    } catch (e) {
      debugPrint('EMULATOR CONNECTION FAILED: $e');
    }
  }

  // Enable persistence in both debug and release modes for better performance
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true, cacheSizeBytes: 104857600);

  // Use the debug provider for development (register its token in Firebase
  // Console) so enforced callable requests work outside the emulators too.
  if (kDebugMode) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: AndroidDebugProvider(),
      providerApple: AppleDebugProvider(),
    );
  } else {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidPlayIntegrityProvider(),
      providerApple: const AppleAppAttestProvider(),
    );
  }
  configLoading();
  await Preferences.initPref();
  // FCM init off the cold-start path — see customer/main.dart for rationale.
  // ignore: discarded_futures
  NotificationService().initInfo();
  Get.put(GlobalController());
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final DarkThemeProvider _themeProvider = DarkThemeProvider();

  @override
  void initState() {
    super.initState();
    getSettingData();
    WidgetsBinding.instance.addObserver(this);
    _loadTheme();
  }

  Future<void> getSettingData() async {
    await FireStoreUtils.getGlobalValueSetting().then((value) {
      if (value != null) {
        Constant.driverLocationUpdate = value.driverLocationUpdate!;
        Constant.distanceType = value.distanceType!;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      _themeProvider.darkTheme =
          await _themeProvider.darkThemePreference.getTheme();
    } catch (e, stack) {
      developer.log("Error loading theme", error: e, stackTrace: stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      behavior: HitTestBehavior.translucent,
      child: ChangeNotifierProvider(
        create: (_) => _themeProvider,
        child: Consumer<DarkThemeProvider>(
          builder: (context, themeProvider, child) {
            return GetMaterialApp(
              title: 'Koolbox Driver'.tr,
              debugShowCheckedModeBanner: false,
              theme: Styles.themeData(
                themeProvider.darkTheme == 0
                    ? true
                    : themeProvider.darkTheme == 1
                        ? false
                        : themeProvider.getSystemThem(),
                context,
              ),
              localizationsDelegates: const [
                CountryLocalizations.delegate,
              ],
              locale: LocalizationService.locale,
              fallbackLocale: LocalizationService.locale,
              translations: LocalizationService(),
              builder: (context, child) {
                return SafeArea(
                    bottom: true,
                    top: false,
                    child: EasyLoading.init()(context, child));
              },
              initialRoute: AppPages.initial,
              getPages: AppPages.routes,
              home: const SplashScreenView(),
            );
          },
        ),
      ),
    );
  }
}

void configLoading() {
  EasyLoading.instance
    ..dismissOnTap = false
    ..userInteractions = false;
}
