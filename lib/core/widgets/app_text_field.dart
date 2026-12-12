import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Labelled Tasky input (A1 phone, T3-1 title, T3-3 budget/date, T7 review).
///
/// Anatomy: label (label-m, optional " *") → 52px white field with a
/// line-strong border and radius 12 → helper text (caption) with an optional
/// "n / max" counter on the trailing side.
///
/// - Prefix such as "+213" with a divider: [prefixText].
/// - Trailing unit such as "DZD": [suffixText].
/// - Date / picker field (T3-3): set [readOnly], [onTap], [leadingIcon] and
///   [trailingIcon].
/// - Multiline review field (T7): set [maxLines] > 1.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.required = false,
    this.hint,
    this.helperText,
    this.errorText,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.enabled = true,
    this.maxLength,
    this.showCounter = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.prefixText,
    this.suffixText,
    this.leadingIcon,
    this.trailingIcon,
    this.focusNode,
    this.textDirection,
    this.validator,
    this.autovalidateMode,
  });

  final String? label;

  /// Appends " *" to the label.
  final bool required;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final TextEditingController? controller;

  /// Used only when no [controller] is given.
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool enabled;
  final int? maxLength;

  /// Shows "length / maxLength" under the field. Requires [maxLength].
  final bool showCounter;
  final int maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;

  /// Fixed text before the input, separated by a vertical divider ("+213").
  final String? prefixText;

  /// Fixed text after the input ("DZD").
  final String? suffixText;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final FocusNode? focusNode;

  /// Forces a text direction. Phone fields default to LTR so digits keep
  /// their order in Arabic.
  final TextDirection? textDirection;

  /// Run by `Form.validate()` (and while typing, see [autovalidateMode]).
  /// Returns the error message, or null when the text is valid. A message
  /// given with [errorText] wins over it.
  final String? Function(String? value)? validator;

  final AutovalidateMode? autovalidateMode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onTextChanged);
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _ownController?.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.showCounter) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: _controller.text,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(_controller.text),
      builder: (formField) => _buildField(context, formField),
    );
  }

  Widget _buildField(BuildContext context, FormFieldState<String> formField) {
    final multiline = widget.maxLines > 1;
    final error = widget.errorText ?? formField.errorText;
    final hasError = error != null;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: color, width: width),
        );

    Widget? prefix;
    if (widget.prefixText != null) {
      prefix = Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppDimensions.spacingL,
          end: AppDimensions.spacingM,
        ),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.prefixText!, style: AppTextStyles.body),
              const SizedBox(width: AppDimensions.spacingM),
              const VerticalDivider(
                width: 1,
                thickness: 1,
                color: AppColors.line,
              ),
            ],
          ),
        ),
      );
    } else if (widget.leadingIcon != null) {
      prefix = Icon(widget.leadingIcon, color: AppColors.ink600);
    }

    Widget? suffix;
    if (widget.suffixText != null) {
      suffix = Padding(
        padding: const EdgeInsetsDirectional.only(end: AppDimensions.spacingL),
        child: Text(
          widget.suffixText!,
          style: AppTextStyles.label.copyWith(color: AppColors.ink600),
        ),
      );
    } else if (widget.trailingIcon != null) {
      suffix = Icon(widget.trailingIcon, color: AppColors.ink600);
    }

    final field = TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      onChanged: (value) {
        formField.didChange(value);
        widget.onChanged?.call(value);
      },
      onSubmitted: widget.onSubmitted,
      onTap: widget.onTap,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      keyboardType:
          widget.keyboardType ?? (multiline ? TextInputType.multiline : null),
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      obscureText: widget.obscureText,
      textDirection:
          widget.textDirection ??
          (widget.keyboardType == TextInputType.phone
              ? TextDirection.ltr
              : null),
      style: AppTextStyles.body,
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.ink500),
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        counterText: '',
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingL,
          vertical: multiline ? AppDimensions.spacingM : 14,
        ),
        prefixIcon: prefix,
        prefixIconConstraints: const BoxConstraints(minWidth: 48),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(minWidth: 48),
        border: border(AppColors.lineStrong),
        enabledBorder: border(
          hasError ? Theme.of(context).colorScheme.error : AppColors.lineStrong,
        ),
        disabledBorder: border(AppColors.line),
        focusedBorder: border(
          hasError ? Theme.of(context).colorScheme.error : AppColors.primary,
          1.5,
        ),
      ),
    );

    final helper = error ?? widget.helperText;
    final showFooter =
        helper != null || (widget.showCounter && widget.maxLength != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.required ? '${widget.label} *' : widget.label!,
            style: AppTextStyles.label,
          ),
          const SizedBox(height: AppDimensions.spacingS),
        ],
        if (multiline)
          field
        else
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.inputHeight,
            ),
            child: field,
          ),
        if (showFooter) ...[
          const SizedBox(height: AppDimensions.spacingS),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: helper == null
                    ? const SizedBox.shrink()
                    : Text(
                        helper,
                        style: AppTextStyles.captionM.copyWith(
                          color: hasError
                              ? Theme.of(context).colorScheme.error
                              : AppColors.ink600,
                        ),
                      ),
              ),
              if (widget.showCounter && widget.maxLength != null) ...[
                const SizedBox(width: AppDimensions.spacingS),
                Text(
                  '${_controller.text.characters.length} / ${widget.maxLength}',
                  style: AppTextStyles.captionM,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
