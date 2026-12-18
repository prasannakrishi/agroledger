import 'package:get/get.dart';

import '../features/dashboard/home_binding.dart';
import '../features/dashboard/home_shell.dart';
import '../features/farms/farm_bindings.dart';
import '../features/farms/farm_detail_page.dart';
import '../features/farms/farm_form_page.dart';
import '../features/startup/splash_binding.dart';
import '../features/startup/splash_page.dart';
import '../features/startup/startup_language_page.dart';
import 'package:agroledger/app_setup/presentation/presentation.dart';

abstract final class Routes {
  static const String splash = '/';
  static const String startup = '/startup';
  static const String home = '/home';
  static const String farmNew = '/farms/new';
  static const String farmDetail = '/farms/:id';
  static const String farmEdit = '/farms/:id/edit';
  static const String appSetup = '/app-setup';

  static String farmDetailPath(String id) => '/farms/$id';
  static String farmEditPath(String id) => '/farms/$id/edit';
}

abstract final class AppPages {
  // `/farms/new` must stay before `/farms/:id` so "new" is not read as an id.
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: Routes.splash,
      page: () => const SplashPage(),
      binding: SplashBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.startup,
      page: () => const StartupLanguagePage(),
    ),
    GetPage<dynamic>(
      name: Routes.home,
      page: () => const HomeShell(),
      binding: HomeBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.farmNew,
      page: () => const FarmFormPage(),
      binding: FarmFormBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.farmEdit,
      page: () => const FarmFormPage(),
      binding: FarmFormBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.farmDetail,
      page: () => const FarmDetailPage(),
      binding: FarmDetailBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.appSetup,
      page: () => const SetupWizardPage(),
    ),
  ];
}
