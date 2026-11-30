import 'dart:async';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/constants/app_constants.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';

class FirebaseNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static String? fid;
  static String? get fidValue =>  fid;

  static Future<bool> requestFcmPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        provisional: false,
        badge: true,
        sound: true,
        carPlay: false,
        criticalAlert: false,
      );

      final isGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;

      if (isGranted) {
        log("Notification permission granted");
        return true;
      }

      log("Notification permission not granted");

      AppToast.show(
        message: "Notification permission not granted",
      );

      return false;
    } catch (e) {
      log("Permission error: $e");
      return false;
    }
  }

  static Future<String?> getInstallationId() async {
    try {
      final messaging = FirebaseReference.firebaseMessaging;

      final fidFuture = messaging.onRegistered.first;

      await messaging.register(
        vapidKey: AppConstants.vapidKey,
        serviceWorkerScriptPath: '/firebase-messaging-sw.js',
      );

      final fid = await fidFuture.timeout(
        const Duration(seconds: 30),
      );

      print('Retrieved FID: $fid');
      return fid;
    } catch (e, stackTrace) {
      print('FCM registration failed: $e');
      print(stackTrace);
      return null;
    }
  }


  // static Future<void> initialize() async {
  //   try {
  //     final messaging = FirebaseMessaging.instance;
  //
  //     final bool supported = await messaging.isSupported();
  //
  //     if (supported) {
  //       log('Firebase Messaging is not supported by this browser.');
  //       return;
  //     }
  //
  //     messaging.onRegistered.listen(
  //           (String fid) {
  //         log('Firebase Installation ID: $fid');
  //
  //         // Save FID to Firestore here.
  //       },
  //       onError: (error) {
  //         log('FCM registration stream error: $error');
  //       },
  //     );
  //
  //     await messaging.register(
  //       vapidKey: AppConstants.vapidKey,
  //       serviceWorkerScriptPath: 'firebase-messaging-sw.js',
  //     );
  //
  //     log('Firebase Messaging registration completed.');
  //   } catch (e, stackTrace) {
  //     log('Firebase Messaging error: $e');
  //     log(stackTrace.toString());
  //   }
  // }

  static Future<void> initialize() async {
    print('========== FCM INITIALIZATION STARTED ==========');

    final permissionGranted = await requestFcmPermission();

    print('Permission granted: $permissionGranted');

    if (!permissionGranted) {
      print('FCM initialization stopped: Permission denied');
      return;
    }

    print('Starting FID registration...');

    final installationId = await getInstallationId();

    print('Installation ID result: $installationId');

    if (installationId != null) {
      fid = installationId;
      print('FCM registration successful: $fid');
    } else {
      print('FCM registration failed: FID is null');
    }
  }


}
