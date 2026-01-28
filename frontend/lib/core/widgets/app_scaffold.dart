import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? action;
  final bool showBack;

  const AppScaffold({
    super.key,
    required this.title,
    required this.child,
    this.action,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPageDark,
      appBar: AppBar(
        automaticallyImplyLeading: showBack,
        backgroundColor: AppColors.bgPanelDark,
        elevation: 0,
        title: Text(title, style: AppText.h3),
        actions: action != null ? [action!] : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}
