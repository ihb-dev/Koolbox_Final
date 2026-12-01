// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use, depend_on_referenced_packages

import 'dart:convert';
import 'dart:developer';
import 'dart:developer' as developer;
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/language_model.dart';
import 'package:admin_panel/app/models/role_permission_model.dart';
import 'package:admin_panel/app/modules/error_screen/bindings/error_screen_binding.dart';
import 'package:admin_panel/app/modules/error_screen/views/error_screen_view.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/services/app_session_controller.dart';
import 'package:admin_panel/app/services/google_maps_loader.dart';
import 'package:admin_panel/app/services/localization_service.dart';
import 'package:admin_panel/app/services/shared_preferences/app_preference.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/notification_service.dart';
import 'package:admin_panel/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'dart:html' as html;
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await reloadPermissions();
  await checkLanguage();
  updateFCMToken();

  usePathUrlStrategy();
  if (kIsWeb) {
    _cleanWebUrl();
  }

  // Fire-and-forget; the create-zone controller awaits GoogleMapsLoader.ready
  // before using the Places API, so we don't block app startup.
  GoogleMapsLoader.load();

  // Register the app-wide session controller as a permanent Get
  // instance. The header widgets (LanguagePopUp + ProfilePopUp) bind to
  // it instead of DashboardScreenController, so navigating between
  // screens no longer disposes them and re-fetches the employee profile
  // / language list on every route change.
  Get.put(AppSessionController(), permanent: true);

  runApp(const MyApp());
}

Future<void> checkLanguage() async {
  try {
    String pref = await AppSharedPreference.getString(AppSharedPreference.languageCodeKey);
    if (pref.isNotEmpty) {
      LanguageModel saved = await Constant.getLanguageData();
      LocalizationService().changeLocale(saved.code!);
      return;
    }
    List<LanguageModel> languages = await FireStoreUtils.getLanguage();
    LanguageModel defaultLang = languages.firstWhere(
      (e) => e.defaultLanguage == true,
      orElse: () => languages.first,
    );
    AppSharedPreference.setString(
      AppSharedPreference.languageCodeKey,
      jsonEncode(defaultLang.toJson()),
    );
    LocalizationService().changeLocale(defaultLang.code!);
  } catch (e, stack) {
    developer.log("Error in checkLanguage:", error: e, stackTrace: stack);
  }
}

Future<void> reloadPermissions() async {
  Constant.currentUserRole = null;
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  try {
    // Do not trust the locally stored role ID. Read the active account and its
    // assigned role from the server before restoring the admin session.
    final account = await FirebaseFirestore.instance
        .collection(CollectionName.admin)
        .doc(user.uid)
        .get(const GetOptions(source: Source.server));
    final accountData = account.data();
    final roleId = accountData?['roleId'];
    if (accountData?['isActive'] != true || roleId is! String || roleId.isEmpty) return;

    final roleDoc = await FirebaseFirestore.instance
        .collection(CollectionName.rolePermissions)
        .doc(roleId)
        .get(const GetOptions(source: Source.server));
    final roleData = roleDoc.data();
    if (roleData != null) {
      Constant.currentUserRole = RolePermissionModel.fromJson(roleData)..id = roleDoc.id;
    }
  } catch (e, stack) {
    // A stale session, denied read or offline server must not crash startup or
    // restore an unverified role. The splash screen returns to login instead.
    developer.log('Could not restore admin permissions', error: e, stackTrace: stack);
  }
}

Future<void> updateFCMToken() async {
  var currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser != null) {
    String? newToken = await NotificationService.getToken();

    if (newToken != null) {
      final value = await FireStoreUtils.getAdminProfile(FireStoreUtils.getCurrentUid());
      if (value != null) {
        EmployeeModel employee = value;
        employee.fcmToken = newToken;
        await FireStoreUtils.updateEmployee(employee);
      } else {
        log("===> Employee Profile Not get..");
      }
    } else {
      log("===> Token Not Available..");
    }
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  DarkThemeProvider themeChangeProvider = DarkThemeProvider();

  @override
  void initState() {
    getCurrentAppTheme();
    getData();
    super.initState();
  }

  void getCurrentAppTheme() async {
    themeChangeProvider.darkTheme = await themeChangeProvider.darkThemePreference.getTheme();
  }

  Future<void> getData() async {
    await FireStoreUtils.getSettings();
    await FireStoreUtils.getGlobalValueSetting().then((value) {
      if (value != null) {
        Constant.driverRadius = value.radius!;
        Constant.driverDistanceType = value.distanceType!;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        return themeChangeProvider;
      },
      child: Consumer<DarkThemeProvider>(
        builder: (context, value, child) {
          return ScreenUtilInit(
              designSize: const Size(390, 844),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (context, child) {
                return GetMaterialApp(
                  scrollBehavior: MyCustomScrollBehavior(),
                  theme: ThemeData(useMaterial3: false, primaryColor: AppThemeData.primaryBlack, primaryTextTheme: const TextTheme(), unselectedWidgetColor: AppThemeData.lynch500),
                  themeMode: ThemeMode.light,
                  debugShowCheckedModeBanner: false,
                  locale: Get.locale ?? LocalizationService.locale,
                  fallbackLocale: LocalizationService.locale,
                  translations: LocalizationService(),
                  title: "Koolbox",
                  builder: EasyLoading.init(),
                  initialRoute: AppPages.INITIAL,
                  getPages: AppPages.routes,
                  unknownRoute: GetPage(name: Routes.ERROR_SCREEN, page: () => const ErrorScreenView(), binding: ErrorScreenBinding(), transition: Transition.fadeIn),
                );
              });
        },
      ),
    );
  }
}

void _cleanWebUrl() {
  final uri = Uri.base;

  if (uri.hasQuery) {
    html.window.history.replaceState(
      null,
      '',
      uri.path.isEmpty ? '/' : uri.path,
    );
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}
