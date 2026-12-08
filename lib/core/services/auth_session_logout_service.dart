import 'package:get/get.dart';

import '../firebase/firebase_reference.dart';
import 'notification/firebase_notification_service.dart';
import '../../shared/utils/app_helpers.dart';
import '../../modules/analytics/admin_analytics_controller.dart';
import '../../modules/authentication/login/login_logic.dart';
import '../../modules/authentication/registration/registration_logic.dart';
import '../../modules/contents/content_controller.dart';
import '../../modules/emergency/emergency_assessments_controller.dart';
import '../../modules/hospitals/hospital_page_controller.dart';
import '../../modules/hospitals/add/admin_add_hospital_logic.dart';
import '../../modules/notification/notification_tool_tip_widget_controller.dart';
import '../../modules/profile/access/admin_access_controller.dart';
import '../../modules/profile/admin_profile_controller.dart';
import '../../modules/users/users_logic.dart';
import '../../modules/users/tabs/admins/admins_controller.dart';
import '../../modules/users/tabs/health_professional/health_professional_controller.dart';
import '../../modules/users/tabs/mothers/mothers_controller.dart';

class AuthSessionLogoutService {
  static Future<void> signOutAndClearSession() async {
    final uid = FirebaseReference.firebaseAuth.currentUser?.uid;

    if (uid != null) {
      try {
        await FirebaseNotificationService.removeCurrentInstallation(uid);
      } catch (_) {}
    }

    try {
      await FirebaseReference.firebaseAuth.signOut();
    } catch (_) {}
    await AppHelpers.clearStorage();
    clearRegisteredUserControllers();
    Get.closeAllSnackbars();
  }

  static void clearRegisteredUserControllers() {
    if (Get.isRegistered<AdminAccessController>()) {
      Get.delete<AdminAccessController>(force: true);
    }
    if (Get.isRegistered<AdminAnalyticsController>()) {
      Get.delete<AdminAnalyticsController>(force: true);
    }
    if (Get.isRegistered<MothersController>()) {
      Get.delete<MothersController>(force: true);
    }
    if (Get.isRegistered<HealthProfessionalController>()) {
      Get.delete<HealthProfessionalController>(force: true);
    }
    if (Get.isRegistered<AdminsController>()) {
      Get.delete<AdminsController>(force: true);
    }
    if (Get.isRegistered<AdminProfileController>()) {
      Get.delete<AdminProfileController>(force: true);
    }
    if (Get.isRegistered<NotificationToolTipWidgetController>()) {
      Get.delete<NotificationToolTipWidgetController>(force: true);
    }
    if (Get.isRegistered<HospitalPageController>()) {
      Get.delete<HospitalPageController>(force: true);
    }
    if (Get.isRegistered<AdminAddHospitalLogic>()) {
      Get.delete<AdminAddHospitalLogic>(force: true);
    }
    if (Get.isRegistered<EmergencyAssessmentsController>()) {
      Get.delete<EmergencyAssessmentsController>(force: true);
    }
    if (Get.isRegistered<ContentController>()) {
      Get.delete<ContentController>(force: true);
    }
    if (Get.isRegistered<UsersLogic>()) {
      Get.delete<UsersLogic>(force: true);
    }
    if (Get.isRegistered<LoginLogic>()) {
      Get.delete<LoginLogic>(force: true);
    }
    if (Get.isRegistered<RegistrationLogic>()) {
      Get.delete<RegistrationLogic>(force: true);
    }
  }
}
