import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'toast.dart';

Future<void> copyTextToClipboard(
  BuildContext context,
  String text, {
  String? label,
}) async {
  if (text.trim().isEmpty) {
    throw ArgumentError.value(text, 'text', 'Text to copy cannot be empty.');
  }

  await Clipboard.setData(ClipboardData(text: text));

  if (context.mounted) {
    AppToast.success(
      '${label ?? 'Text'} copied to clipboard',
      context: context,
    );
  }
}
