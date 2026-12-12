import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Six digit boxes for the one-time code (A3).
///
/// A single invisible [TextField] takes the input, so paste, SMS autofill
/// and backspace all work; the boxes only display it. Always left-to-right,
/// also in Arabic.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.onCompleted,
    this.length = 6,
    this.hasError = false,
    this.enabled = true,
    this.semanticLabel,
    this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final int length;
  final bool hasError;
  final bool enabled;
  final String? semanticLabel;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    _focusNode.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focusNode.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted(value);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final focused = _focusNode.hasFocus;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < widget.length; i++)
                _Box(
                  digit: i < text.length ? text[i] : '',
                  active:
                      focused &&
                      widget.enabled &&
                      (i == text.length ||
                          (i == widget.length - 1 &&
                              text.length == widget.length)),
                  hasError: widget.hasError,
                ),
            ],
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              // Invisible, but screen readers must still find the field.
              alwaysIncludeSemantics: true,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: true,
                // readOnly instead of enabled: false, so the field keeps its
                // focus (and the keyboard stays open) while a code is checked.
                readOnly: !widget.enabled,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
                decoration: InputDecoration.collapsed(
                  hintText: widget.semanticLabel,
                ),
                onChanged: _onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.digit,
    required this.active,
    required this.hasError,
  });

  final String digit;
  final bool active;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final Color borderColor;
    final double width;
    if (hasError) {
      borderColor = AppColors.primary700;
      width = 1.5;
    } else if (active) {
      borderColor = AppColors.primary;
      width = 2;
    } else {
      borderColor = digit.isEmpty ? AppColors.lineStrong : AppColors.ink500;
      width = 1;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 46,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: borderColor, width: width),
      ),
      child: Text(digit, style: AppTextStyles.title),
    );
  }
}
