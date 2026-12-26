import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/routing/app_router.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_cubit.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_service.dart';
import 'package:rahhala_app/core/widgets/brand_logo.dart';

/// Shown while the app finds out where to start.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocListener<AppBootstrapCubit, AppBootstrapState>(
      listener: (context, state) {
        if (state is AppBootstrapReady) {
          context.go(_routeFor(state.result.destination));
        } else if (state is AppBootstrapError) {
          context.go(AppRoutes.welcome);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLogo(width: 240),
              const SizedBox(height: 20),
              Text(
                context.l10n.splashSubtitle,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _routeFor(BootstrapDestination destination) => switch (destination) {
        BootstrapDestination.onboarding => AppRoutes.onboarding,
        BootstrapDestination.home => AppRoutes.home,
        BootstrapDestination.welcome => AppRoutes.welcome,
      };
}
