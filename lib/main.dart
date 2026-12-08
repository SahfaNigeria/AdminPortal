import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jambomama_nigeria_admin_portal/core/helpers/dependencies.dart'
    as dep;
import 'package:jambomama_nigeria_admin_portal/core/services/notification/firebase_notification_service.dart';
import 'package:jambomama_nigeria_admin_portal/firebase_options.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart' as wp;
import 'package:google_fonts/google_fonts.dart';
import 'package:jambomama_nigeria_admin_portal/core/routes/route_helper.dart';
import 'package:jambomama_nigeria_admin_portal/shared/constants/app_constants.dart';
import 'package:jambomama_nigeria_admin_portal/core/services/auth_session_logout_service.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/app_helpers.dart';

import 'core/theme/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  wp.setUrlStrategy(wp.PathUrlStrategy());
  await dep.init();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  try {
    await FirebaseAuth.instance
        .authStateChanges()
        .first
        .timeout(const Duration(seconds: 10));
  } on TimeoutException {
    debugPrint(
      'Firebase Auth state was not resolved within 10 seconds.',
    );
  }
  runApp(const MyApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(FirebaseNotificationService.initialize());
    var ignoreInitialAuthState = true;
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (ignoreInitialAuthState) {
        ignoreInitialAuthState = false;
        return;
      }
      if (user != null) return;
      unawaited(AppHelpers.clearStorage());
      AuthSessionLogoutService.clearRegisteredUserControllers();
      RouteHelpers.goRouter.goNamed(RouteHelpers.adminLogin);
    });
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return MaterialApp.router(
      title: AppConstants.appName,
      themeAnimationCurve: Curves.linear,
      routerConfig: RouteHelpers.goRouter,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.primary,
          surface: AppColors.surface,
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: GoogleFonts.poppinsTextTheme(textTheme),
      ),
    );
  }
}
