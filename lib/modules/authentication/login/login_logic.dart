import 'dart:developer';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jambomama_nigeria_admin_portal/core/services/notification/firebase_notification_service.dart';
import '../../../core/firebase/firebase_reference.dart';
import '../../../core/routes/route_helper.dart';
import '../../../shared/constants/app_constants.dart';
import '../../../shared/utils/firebase_error.dart';
import '../../../shared/utils/toast.dart';

class LoginLogic extends GetxController {
  late TextEditingController emailController, passwordController;

  final FlutterSecureStorage flutterSecureStorage;

  final GlobalKey<FormState> loginFormStateKey = GlobalKey<FormState>();

  var isLoginComplete = false.obs;

  RxBool isPasswordVisible = false.obs;

  RxBool isSubmitting = false.obs;
  bool _isClearingForm = false;

  LoginLogic({required this.flutterSecureStorage});

  @override
  void onInit() {
    // TODO: implement onInit
    emailController = TextEditingController();
    passwordController = TextEditingController();
    super.onInit();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void onValidationChanged() {
    if (_isClearingForm) return;
    final formState = loginFormStateKey.currentState;
    if (formState != null) {
      isLoginComplete.value = formState.validate();
    }
  }

  void clearForm() {
    _isClearingForm = true;
    try {
      loginFormStateKey.currentState?.reset();
      emailController.clear();
      passwordController.clear();
      isLoginComplete.value = false;
    } finally {
      _isClearingForm = false;
    }
  }

  Future<void> adminLogin(BuildContext context) async {
    try {
      isSubmitting.value = true;
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      final userCredential = await FirebaseReference.firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);
      if (userCredential.user?.uid != null) {
        await FirebaseNotificationService.registerInstallation(
          userCredential.user!.uid,
        );
        isSubmitting.value = false;
        await flutterSecureStorage.write(
          key: AppConstants.adminIdKey,
          value: userCredential.user?.uid,
        );
        Get.focusScope?.unfocus();
        clearForm();
        context.goNamed(RouteHelpers.adminAnalytics);
      } else {
        isSubmitting.value = false;
        AppToast.error("Something went wrong");
      }
    } catch (e) {
      log("Admin Login Error $e");
      isSubmitting.value = false;
      FirebaseError.handle(e);
    }
  }
}
