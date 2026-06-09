import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SingleChildScrollView(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthHeaderPanel extends StatelessWidget {
  const AuthHeaderPanel({
    super.key,
    required this.title,
    this.subtitle,
    this.showLogo = true,
    this.height = 180,
  });

  final String title;
  final String? subtitle;
  final bool showLogo;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColor.primaryColor, AppColor.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: SizedBox(
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showLogo)
              const AppBrandLogo(
                size: 62,
                imageSize: 36,
              ),
            if (showLogo) const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColor.white,
              ),
            ),
            if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AuthTextInput extends StatefulWidget {
  const AuthTextInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.suffixIcon,
    this.onTap,
    this.validator,
    this.fillColor,
    this.labelColor,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final int maxLines;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final Color? fillColor;
  final Color? labelColor;

  @override
  State<AuthTextInput> createState() => _AuthTextInputState();
}

class _AuthTextInputState extends State<AuthTextInput> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: widget.labelColor ??
                (Theme.of(context).brightness == Brightness.dark
                    ? AppColor.darkTextPrimary
                    : AppColor.textPrimary),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: _obscureText,
          readOnly: widget.readOnly || widget.onTap != null,
          maxLines: widget.maxLines,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColor.darkTextPrimary
                : AppColor.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          validator: widget.validator ??
              (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'هذا الحقل مطلوب';
                }
                return null;
              },
          onTap: widget.onTap,
          textDirection: TextDirection.rtl,
          decoration: _fieldDecoration(
            context: context,
            hintText: widget.hint ?? widget.label,
            fillColor: widget.fillColor,
            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                    icon: Icon(
                      _obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColor.darkTextSecondary
                          : AppColor.textSecondary,
                    ),
                  )
                : widget.suffixIcon,
          ),
        ),
      ],
    );
  }
}

class AuthDropdownField extends StatelessWidget {
  const AuthDropdownField({
    super.key,
    required this.label,
    required this.items,
    this.value,
    this.onChanged,
    this.fillColor,
    this.labelColor,
    this.hint,
  });

  final String label;
  final List<String> items;
  final String? value;
  final ValueChanged<String?>? onChanged;
  final Color? fillColor;
  final Color? labelColor;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: labelColor ??
                (Theme.of(context).brightness == Brightness.dark
                    ? AppColor.darkTextPrimary
                    : AppColor.textPrimary),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColor.darkTextPrimary
                : AppColor.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColor.darkTextPrimary
                          : AppColor.textPrimary,
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
          validator: (selectedValue) {
            if (selectedValue == null || selectedValue.trim().isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            return null;
          },
          decoration: _fieldDecoration(
            context: context,
            hintText: hint ?? 'اختر قيمة',
            fillColor: fillColor,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColor.darkTextSecondary
                : AppColor.textSecondary,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
      ],
    );
  }
}

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColor.primaryColor,
          foregroundColor: foregroundColor ?? AppColor.white,
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class SecondaryOutlinedButton extends StatelessWidget {
  const SecondaryOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final currentForeground = foregroundColor ?? context.adaptiveTextPrimary;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          side: BorderSide(color: borderColor ?? AppColor.stroke),
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: currentForeground,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label = 'أو'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: context.adaptiveStroke)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: context.adaptiveStroke)),
      ],
    );
  }
}

class RegistrationStepIndicator extends StatelessWidget {
  const RegistrationStepIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 3,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps * 2 - 1, (index) {
        if (index.isOdd) {
          final isCompleted = index ~/ 2 < currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: isCompleted ? AppColor.primaryColor : AppColor.stroke,
            ),
          );
        }

        final stepIndex = index ~/ 2;
        final isActive = stepIndex == currentStep;
        final isCompleted = stepIndex < currentStep;

        return Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: isActive || isCompleted
                ? AppColor.primaryColor
                : context.adaptiveSurface,
            border: Border.all(
              color: isActive || isCompleted
                  ? AppColor.primaryColor
                  : context.adaptiveStroke,
            ),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: isCompleted
              ? const Icon(
                  Icons.check_rounded,
                  color: AppColor.white,
                  size: 18,
                )
              : Text(
                  '${stepIndex + 1}',
                  style: TextStyle(
                    color: isActive ? AppColor.white : AppColor.primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        );
      }),
    );
  }
}

InputDecoration _fieldDecoration({
  required String hintText,
  Color? fillColor,
  Widget? suffixIcon,
  BuildContext? context,
}) {
  // Get theme-aware colors
  final isDarkMode =
      context != null && Theme.of(context).brightness == Brightness.dark;
  final hintColor = isDarkMode ? AppColor.darkTextHint : AppColor.textHint;
  final labelColor =
      isDarkMode ? AppColor.darkTextSecondary : AppColor.textSecondary;
  final inputFillColor =
      fillColor ?? (isDarkMode ? AppColor.darkInputFill : AppColor.inputFill);

  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: hintColor,
      fontWeight: FontWeight.w500,
      fontSize: 14,
    ),
    labelStyle: TextStyle(
      color: labelColor,
      fontWeight: FontWeight.w500,
      fontSize: 14,
    ),
    errorStyle: const TextStyle(
      color: AppColor.error,
      fontWeight: FontWeight.w400,
      fontSize: 12,
    ),
    fillColor: inputFillColor,
    filled: true,
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(
        color: AppColor.primaryColor,
        width: 1.4,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(
        color: AppColor.error,
        width: 1.4,
      ),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(
        color: AppColor.error,
        width: 1.4,
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 16,
    ),
  );
}
