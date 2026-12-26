import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/routing/app_router.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_cubit.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_service.dart';
import 'package:rahhala_app/core/update/app_update_service.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/core/widgets/brand_logo.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';

/// Shown while the app finds out where to start.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<AppBootstrapCubit, AppBootstrapState>(
      listener: (context, state) {
        if (state is AppBootstrapReady) {
          context.go(_routeFor(state.result.destination));
        } else if (state is AppBootstrapError) {
          context.go(AppRoutes.welcome);
        }
      },
      builder: (context, state) => Scaffold(
        body: state is AppBootstrapBlocked
            ? SafeArea(child: _Blocked(status: state.status))
            : Center(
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

/// Says why the app cannot be used now and what to do about it.
class _Blocked extends StatelessWidget {
  const _Blocked({required this.status});

  final AppUpdateStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (status.requirement == AppUpdateRequirement.maintenance) {
      return MessageView(
        icon: Icons.construction_rounded,
        title: l10n.maintenanceTitle,
        message: status.message ?? l10n.maintenanceMessage,
        actionLabel: l10n.commonTryAgain,
        onAction: context.read<AppBootstrapCubit>().initialize,
      );
    }
    final store = Uri.tryParse(status.storeUrl ?? '');
    return MessageView(
      icon: Icons.system_update_rounded,
      title: l10n.updateRequiredTitle,
      message: status.message ?? l10n.updateRequiredMessage,
      actionLabel: l10n.updateNow,
      onAction: store == null || !store.isScheme('https')
          ? null
          : () => unawaited(openExternal(context, store)),
    );
  }
}
