import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/copy_to_clipboard_widget.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('copies the supplied value and confirms the action',
      (WidgetTester tester) async {
    String? copiedText;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText =
            (call.arguments as Map<Object?, Object?>)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CopyToClipboardButton(
              value: 'person@example.com',
              label: 'Email',
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Copy Email'));
    await tester.pumpAndSettle();

    expect(copiedText, 'person@example.com');
    expect(find.text('Email copied to clipboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
