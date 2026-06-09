import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_state.dart';

/// Widget that guards routes requiring authentication
class RequireAuthGuard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onAuthFailed;

  const RequireAuthGuard({
    super.key,
    required this.child,
    this.onAuthFailed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          return child;
        }

        // Trigger callback on auth failure (e.g., navigate to login)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onAuthFailed?.call();
        });

        return const UnauthorizedPage();
      },
    );
  }
}

/// Widget that guards routes requiring specific roles
class RequireRoleGuard extends StatelessWidget {
  final Widget child;
  final List<AuthRole> requiredRoles;
  final VoidCallback? onRoleFailed;

  const RequireRoleGuard({
    super.key,
    required this.child,
    required this.requiredRoles,
    this.onRoleFailed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status != AuthStatus.authenticated || state.session == null) {
          return const UnauthorizedPage();
        }

        // Check if user has any of the required roles
        if (requiredRoles.contains(state.session!.role)) {
          return child;
        }

        // Trigger callback on role check failure
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onRoleFailed?.call();
        });

        return ForbiddenPage(
          requiredRoles: requiredRoles,
          userRole: state.session!.role,
        );
      },
    );
  }
}

/// Widget that guards admin-only routes
class RequireAdminGuard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onRoleFailed;

  const RequireAdminGuard({
    super.key,
    required this.child,
    this.onRoleFailed,
  });

  @override
  Widget build(BuildContext context) {
    return RequireRoleGuard(
      requiredRoles: const [AuthRole.admin],
      onRoleFailed: onRoleFailed,
      child: child,
    );
  }
}

/// Widget that guards specialist-only routes
class RequireSpecialistGuard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onRoleFailed;

  const RequireSpecialistGuard({
    super.key,
    required this.child,
    this.onRoleFailed,
  });

  @override
  Widget build(BuildContext context) {
    return RequireRoleGuard(
      requiredRoles: const [AuthRole.specialist],
      onRoleFailed: onRoleFailed,
      child: child,
    );
  }
}

/// Widget that guards parent/guardian-only routes
class RequireGuardianGuard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onRoleFailed;

  const RequireGuardianGuard({
    super.key,
    required this.child,
    this.onRoleFailed,
  });

  @override
  Widget build(BuildContext context) {
    return RequireRoleGuard(
      requiredRoles: const [AuthRole.guardian],
      onRoleFailed: onRoleFailed,
      child: child,
    );
  }
}

/// Unauthorized page shown when user is not authenticated
class UnauthorizedPage extends StatelessWidget {
  const UnauthorizedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('غير مصرح'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'يجب تسجيل الدخول للمتابعة',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                Routes.loginScreen,
                (route) => false,
              ),
              child: const Text('تسجيل الدخول'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forbidden page shown when user doesn't have required role
class ForbiddenPage extends StatelessWidget {
  final List<AuthRole> requiredRoles;
  final AuthRole userRole;

  const ForbiddenPage({
    super.key,
    required this.requiredRoles,
    required this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محظور'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.block,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'ليس لديك صلاحية الوصول لهذه الصفحة',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'دورك الحالي: ${userRole.arabicLabel}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('رجوع'),
            ),
          ],
        ),
      ),
    );
  }
}
