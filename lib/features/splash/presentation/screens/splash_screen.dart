import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _minimumDelayPassed = false;
  bool _navigated = false;
  AuthState? _latestState;

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().restoreSession();
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) {
        return;
      }
      _minimumDelayPassed = true;
      _tryNavigate();
    });
  }

  void _tryNavigate([AuthState? state]) {
    if (_navigated || !mounted) {
      return;
    }

    final resolvedState = state ?? _latestState;
    if (!_minimumDelayPassed ||
        resolvedState == null ||
        !resolvedState.hasResolvedSession) {
      return;
    }

    _navigated = true;
    final targetRoute = resolvedState.isAuthenticated
        ? _homeRouteForRole(resolvedState.session!.role)
        : Routes.loginScreen;

    Navigator.of(context).pushReplacementNamed(targetRoute);
  }

  String _homeRouteForRole(AuthRole role) {
    return switch (role) {
      AuthRole.admin => Routes.adminDashboardScreen,
      AuthRole.specialist => Routes.specialistHomeScreen,
      AuthRole.guardian => Routes.homeScreen,
    };
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        _latestState = state;
        _tryNavigate(state);
      },
      child: Scaffold(
        backgroundColor: AppColor.primaryColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              AppBrandLogo(size: 120, imageSize: 74),
              SizedBox(height: 24),
              Text(
                'رفيق',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColor.white,
                  fontFamily: 'Tajawal',
                ),
              ),
              SizedBox(height: 8),
              Text(
                'رفيق داعم لأطفال الشلل الدماغي',
                style: TextStyle(
                  fontSize: 17,
                  color: Colors.white70,
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
