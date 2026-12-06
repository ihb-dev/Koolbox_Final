import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:country_code_picker/country_code_picker.dart';
import 'package:customer/app/routes/app_pages.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/global_controller.dart';
import 'package:customer/firebase_options.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:cloud_functions/cloud_functions.dart";
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'app/modules/splash_screen/views/splash_screen_view.dart';
import 'services/localization_service.dart';
import 'themes/styles.dart';
import 'utils/dark_theme_provider.dart';
import 'utils/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Preferences.initPref();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e, stackTrace) {
    debugPrint('FIREBASE INITIALIZATION ERROR: $e');
    debugPrintStack(stackTrace: stackTrace);
    rethrow;
  }

  // ============================================================
  // EMULATOR MODE: pass --dart-define=USE_EMULATORS=true to flutter run
  // Android emulator (AVD): host defaults to 10.0.2.2
  // Physical device: --dart-define=EMULATOR_HOST=192.168.1.100 (your PC IP)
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
    debugPrint('==========================================================');
    debugPrint('  KOOLBOX EMULATOR MODE ACTIVE');
    try {
      await FirebaseAuth.instance.useAuthEmulator(host, authPort);
      FirebaseFirestore.instance.useFirestoreEmulator(host, firestorePort);
      FirebaseFunctions.instanceFor(region: 'us-central1')
          .useFunctionsEmulator(host, functionsPort);
      FirebaseStorage.instance.useStorageEmulator(host, storagePort);
      debugPrint('  Auth      => $host:$authPort');
      debugPrint('  Firestore => $host:$firestorePort');
      debugPrint('  Functions => $host:$functionsPort');
      debugPrint('  Storage   => $host:$storagePort');
    } catch (e) {
      debugPrint('EMULATOR CONFIGURATION FAILED: $e');
      // Never continue with a partially configured set of Firebase services.
      rethrow;
    }
    debugPrint('==========================================================');
  }
  // Enable persistence in both debug and release modes for better performance
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true, cacheSizeBytes: 104857600);

  // Use appropriate Firebase App Check providers based on build mode
  if (kDebugMode) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: kIsWeb ? WebDebugProvider() : null,
      providerAndroid: AndroidDebugProvider(),
      providerApple: AppleDebugProvider(),
    );
  } else if (kIsWeb) {
    const recaptchaKey = String.fromEnvironment('KOOLBOX_RECAPTCHA_V3_KEY');
    if (recaptchaKey.isEmpty) {
      debugPrint(
          'APP CHECK WARNING: KOOLBOX_RECAPTCHA_V3_KEY is not configured.');
    } else {
      await FirebaseAppCheck.instance.activate(
        providerWeb: ReCaptchaV3Provider(recaptchaKey),
      );
    }
  } else {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidPlayIntegrityProvider(),
      providerApple: const AppleAppAttestProvider(),
    );
  }

  configLoading();
  Constant.getAddress();
  // Fire-and-forget — FCM token / handler registration can complete after
  // the first frame draws. Awaiting it here adds ~150–400 ms to cold start
  // for no user benefit.
  // ignore: discarded_futures
  NotificationService().initInfo();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  DarkThemeProvider themeChangeProvider = DarkThemeProvider();

  @override
  void initState() {
    getCurrentAppTheme();
    getSettingData();
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    getCurrentAppTheme();
  }

  Future<void> getSettingData() async {
    final value = await FireStoreUtils.getGlobalValueSetting();
    if (value != null) {
      Constant.driverRadius = value.radius!;
      Constant.restaurantRadius = value.restaurantRadius!;
      Constant.restaurantDistanceType = value.distanceType!;
      Constant.driverDeliveryChargeModel = value.deliveryCharge;
      Constant.driverLocationUpdate = value.driverLocationUpdate!;
    }
    await FireStoreUtils.getPlatFormFeeSetting();
    await FireStoreUtils.getRewardSetting();
  }

  void getCurrentAppTheme() async {
    themeChangeProvider.darkTheme =
        await themeChangeProvider.darkThemePreference.isDarkThemee();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      behavior: HitTestBehavior.translucent,
      child: ChangeNotifierProvider(
        create: (_) {
          return themeChangeProvider;
        },
        child: Consumer<DarkThemeProvider>(
          builder: (context, value, child) {
            return GetMaterialApp(
                title: 'Koolbox'.tr,
                debugShowCheckedModeBanner: false,
                theme: Styles.themeData(
                    themeChangeProvider.darkTheme == 0
                        ? true
                        : themeChangeProvider.darkTheme == 1
                            ? false
                            : themeChangeProvider.getSystemThem(),
                    context),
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
                home: GetBuilder<GlobalController>(
                    init: GlobalController(),
                    builder: (context) {
                      return const SplashScreenView();
                    }));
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
