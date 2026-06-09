import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/routing/route_guards.dart';
import 'package:rafiq_app/features/admin/presentation/pages/admin_shell_page.dart';
import 'package:rafiq_app/features/admin/presentation/pages/media_library_page.dart';
import 'package:rafiq_app/features/admin/presentation/pages/user_management_page.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/pages/account_settings_page.dart';
import 'package:rafiq_app/features/auth/presentation/pages/auth_page.dart';
import 'package:rafiq_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:rafiq_app/features/auth/presentation/pages/registration_success_page.dart';
import 'package:rafiq_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_shell_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_shell_page.dart';
import 'package:rafiq_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:rafiq_app/features/workspace/presentation/pages/child_workspace_page.dart';
import 'package:rafiq_app/features/workspace/presentation/pages/children_list_page.dart';
import 'package:rafiq_app/features/workspace/presentation/pages/exercise_library_page.dart';

import 'routes.dart';

class AppRouter {
  Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splashScreen:
        return _createRoute(settings, const SplashScreen());
      case Routes.signupScreen:
        return _createRoute(settings, const AuthPage(mode: AuthMode.signup));
      case Routes.parentRegistrationScreen:
        return _createRoute(
          settings,
          const AuthPage(
            mode: AuthMode.signup,
            forcedRole: AuthRole.guardian,
          ),
        );
      case Routes.specialistRegistrationScreen:
        return _createRoute(
          settings,
          const AuthPage(
            mode: AuthMode.signup,
            forcedRole: AuthRole.specialist,
          ),
        );
      case Routes.loginScreen:
        return _createRoute(settings, const AuthPage(mode: AuthMode.login));
      case Routes.registrationSuccessScreen:
        return _createRoute(settings, const RegistrationSuccessPage());
      case Routes.forgotPasswordScreen:
        return _createRoute(settings, const ForgotPasswordPage());
      case Routes.resetPasswordScreen:
        return _createRoute(settings, const ResetPasswordPage());
      case Routes.accountSettingsScreen:
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: const AccountSettingsPage(),
          ),
        );
      case Routes.adminDashboardScreen:
        return _createRoute(
          settings,
          RequireAdminGuard(
            child: const AdminShellPage(),
          ),
        );
      case Routes.userManagementScreen:
        return _createRoute(
          settings,
          RequireAdminGuard(
            child: const UserManagementPage(),
          ),
        );
      case Routes.mediaLibraryScreen:
        return _createRoute(
          settings,
          RequireAdminGuard(
            child: const MediaLibraryPage(),
          ),
        );
      case Routes.childrenListScreen:
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: const ChildrenListPage(),
          ),
        );
      case Routes.exerciseLibraryScreen:
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: const ExerciseLibraryPage(),
          ),
        );
      case Routes.childWorkspaceScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 0),
          ),
        );
      case Routes.childOverviewScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 0),
          ),
        );
      case Routes.childAppointmentsScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 1),
          ),
        );
      case Routes.childMedicalReportsScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 2),
          ),
        );
      case Routes.childTreatmentPlansScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 3),
          ),
        );
      case Routes.childSessionsScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 4),
          ),
        );
      case Routes.childMessagesScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 5),
          ),
        );
      case Routes.childProgressReportsScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(
          settings,
          RequireAuthGuard(
            child: _buildChildWorkspace(args, 6),
          ),
        );
      case Routes.homeScreen:
      case Routes.parentDashboardScreen:
        return _createRoute(
          settings,
          RequireGuardianGuard(
            child: const GuardianShellPage(),
          ),
        );
      case Routes.specialistHomeScreen:
      case Routes.specialistDashboardScreen:
        return _createRoute(
          settings,
          RequireSpecialistGuard(
            child: const SpecialistShellPage(),
          ),
        );
      default:
        return _createRoute(settings, const AuthPage(mode: AuthMode.login));
    }
  }

  ChildWorkspacePage _buildChildWorkspace(
    Map<String, dynamic>? args,
    int defaultTab,
  ) {
    return ChildWorkspacePage(
      childName: (args?['childName'] as String?) ?? 'الطفل',
      childId: args?['childId'] as String?,
      initialTab: (args?['initialTab'] as int?) ?? defaultTab,
    );
  }

  PageRouteBuilder<dynamic> _createRoute(RouteSettings settings, Widget page) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: AppMotionDurations.emphasized,
      reverseTransitionDuration: AppMotionDurations.normal,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final media = MediaQuery.maybeOf(context);
        final reduceMotion = (media?.disableAnimations ?? false) ||
            (media?.accessibleNavigation ?? false);

        if (reduceMotion) {
          return child;
        }

        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotionCurves.entrance,
          reverseCurve: AppMotionCurves.emphasized,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
