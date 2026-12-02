import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/constants/app_constants.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';

class FirebaseNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static String? fid;
  static String? get fidValue => fid;
  static String? get fcmTokenValue => _fcmToken;
  static String? _fcmToken;
  static Future<void>? _initializationFuture;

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

      log('Retrieved FID: $fid');
      return fid;
    } catch (e, stackTrace) {
      log('FCM registration failed: $e');
      log(stackTrace.toString());
      return null;
    }
  }

  static Future<String?> getWebPushToken() async {
    try {
      final token = await _messaging.getToken(
        vapidKey: AppConstants.vapidKey,
      );
      _fcmToken = token;
      return token;
    } catch (e, stackTrace) {
      log("FCM web push token error: $e");
      log(stackTrace.toString());
      return null;
    }
  }

  static Future<void> registerInstallation(String adminId) async {
    if (fid == null || fid!.trim().isEmpty) {
      await initialize();
    }
    final installationId = fid?.trim();
    if (installationId == null || installationId.isEmpty) return;

    final fcmToken = await getWebPushToken();
    await FirebaseReference.admins
        .doc(adminId)
        .collection(FirebaseReference.notificationIdSubCollection)
        .doc(installationId)
        .set({
      'fid': installationId,
      'fcmToken': fcmToken,
      'adminId': adminId,
      'platform': 'web',
      'notificationsEnabled': fcmToken != null,
      'active': fcmToken != null,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> removeCurrentInstallation(String adminId) async {
    final installationId = fid?.trim();
    if (installationId == null || installationId.isEmpty) return;

    await FirebaseReference.admins
        .doc(adminId)
        .collection(FirebaseReference.notificationIdSubCollection)
        .doc(installationId)
        .update({
      'active': false,
      'notificationsEnabled': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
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

  static Future<void> initialize() {
    final pendingInitialization = _initializationFuture;
    if (pendingInitialization != null) return pendingInitialization;

    final initialization = _initialize();
    _initializationFuture = initialization;
    return initialization.whenComplete(() {
      if (identical(_initializationFuture, initialization)) {
        _initializationFuture = null;
      }
    });
  }

  static Future<void> _initialize() async {
    log('========== FCM INITIALIZATION STARTED ==========');

    final permissionGranted = await requestFcmPermission();

    log('Permission granted: $permissionGranted');

    if (!permissionGranted) {
      log('FCM initialization stopped: Permission denied');
      return;
    }

    log('Starting FID registration...');

    final installationId = await getInstallationId();

    log('Installation ID result: $installationId');

    if (installationId != null) {
      fid = installationId;
      log('FCM registration successful: $fid');
    } else {
      log('FCM registration failed: FID is null');
    }
  }
}
