import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../utils/clipboard_helper.dart';

class CopyToClipboardButton extends StatefulWidget {
  final String value;
  final String? label;
  final double iconSize;

  const CopyToClipboardButton({
    Key? key,
    required this.value,
    this.label,
    this.iconSize = 15,
  }) : super(key: key);

  @override
  State<CopyToClipboardButton> createState() => _CopyToClipboardButtonState();
}

class _CopyToClipboardButtonState extends State<CopyToClipboardButton> {
  bool _isCopied = false;
  Timer? _copiedTimer;

  Future<void> _copy() async {
    await copyTextToClipboard(
      context,
      widget.value,
      label: widget.label,
    );
    if (!mounted) return;

    setState(() => _isCopied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label?.trim();
    const copiedColor = Color(0xFF2E7D32);
    final foregroundColor = _isCopied ? copiedColor : AppColors.primary;
    final tooltip = _isCopied
        ? 'Copied'
        : label == null || label.isEmpty
            ? 'Copy to clipboard'
            : 'Copy $label';

    return IconButton(
      tooltip: tooltip,
      onPressed: _copy,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: foregroundColor.withValues(alpha: 0.08),
        foregroundColor: foregroundColor,
        overlayColor: foregroundColor.withValues(alpha: 0.12),
        side: BorderSide(
          color: foregroundColor.withValues(alpha: 0.18),
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        child: Icon(
          _isCopied ? Icons.check_rounded : Icons.content_copy_rounded,
          key: ValueKey<bool>(_isCopied),
          size: widget.iconSize,
        ),
      ),
    );
  }
}
