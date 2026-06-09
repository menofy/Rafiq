import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.prefixIcon = Icons.search_rounded,
    this.trailing,
  });

  final String hint;
  final IconData prefixIcon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: trailing,
        fillColor: context.adaptiveInputFill,
      ),
    );
  }
}
