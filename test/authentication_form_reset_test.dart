import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/authentication/login/login_logic.dart';
import 'package:jambomama_nigeria_admin_portal/modules/authentication/registration/registration_logic.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('login clears fields without showing validation errors',
      (tester) async {
    final logic = LoginLogic(
      flutterSecureStorage: const FlutterSecureStorage(),
    );
    logic.onInit();
    addTearDown(logic.dispose);

    await _pumpForm(
      tester,
      formKey: logic.loginFormStateKey,
      controller: logic.emailController,
      onChanged: logic.onValidationChanged,
    );

    await tester.enterText(find.byType(TextFormField), 'admin@example.com');
    expect(logic.isLoginComplete.value, isTrue);

    logic.clearForm();
    await tester.pump();

    expect(logic.emailController.text, isEmpty);
    expect(logic.isLoginComplete.value, isFalse);
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('registration clears fields without showing validation errors',
      (tester) async {
    final logic = RegistrationLogic(
      flutterSecureStorage: const FlutterSecureStorage(),
    );
    logic.onInit();
    addTearDown(logic.dispose);

    await _pumpForm(
      tester,
      formKey: logic.registerFormStateKey,
      controller: logic.userNameController,
      onChanged: logic.onValidationChanged,
    );

    await tester.enterText(find.byType(TextFormField), 'Admin');
    expect(logic.isRegistrationComplete.value, isTrue);

    logic.clearForm();
    await tester.pump();

    expect(logic.userNameController.text, isEmpty);
    expect(logic.isRegistrationComplete.value, isFalse);
    expect(find.text('Required'), findsNothing);
  });
}

Future<void> _pumpForm(
  WidgetTester tester, {
  required GlobalKey<FormState> formKey,
  required TextEditingController controller,
  required VoidCallback onChanged,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Form(
          key: formKey,
          onChanged: onChanged,
          child: TextFormField(
            controller: controller,
            validator: (value) => value?.isNotEmpty == true ? null : 'Required',
          ),
        ),
      ),
    ),
  );
}
