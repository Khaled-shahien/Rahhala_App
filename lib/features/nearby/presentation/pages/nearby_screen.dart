import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/features/nearby/domain/cubit/nearby_cubit.dart';
import 'package:rahhala_app/features/nearby/domain/cubit/nearby_state.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';
import 'package:rahhala_app/features/nearby/presentation/pages/nearby_places_page.dart';

/// Restaurants, cafes and help around the traveller.
class NearbyScreen extends StatelessWidget {
  const NearbyScreen({super.key, this.isGuest = false});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    if (isGuest || !sl<AuthSessionService>().hasToken) {
      return LoginPrompt(
        icon: Icons.near_me_outlined,
        title: context.l10n.nearbyLoginRequired,
        message: context.l10n.nearbyLoginMessage,
      );
    }
    return BlocProvider(
      create: (_) => sl<NearbyCubit>()..loadIfAllowed(),
      child: const _NearbyBody(),
    );
  }
}

class _NearbyBody extends StatelessWidget {
  const _NearbyBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NearbyCubit>();

    return BlocBuilder<NearbyCubit, NearbyState>(
      builder: (context, state) => switch (state) {
        NearbyPlacesLoaded() => NearbyPlacesPage(state: state),
        NearbyLocationLoading() => _Working(l10n.nearbyGettingLocation),
        NearbyPlacesLoading() => _Working(l10n.nearbyFindingPlaces),
        NearbyError(:final message) => MessageView(
            icon: Icons.wrong_location_outlined,
            title: message,
            actionLabel: l10n.commonTryAgain,
            onAction: cubit.requestLocationAndLoad,
          ),
        // Asking again shows no question once it was refused for good, so
        // this leads to where it can be allowed.
        NearbyLocationPermanentlyDenied() => _BlockedLocation(cubit: cubit),
        NearbyLocationDenied() => MessageView(
            icon: Icons.location_off_outlined,
            title: l10n.nearbyPermDenied,
            message: l10n.nearbyPermissionDesc,
            actionLabel: l10n.nearbyAllowAccess,
            onAction: cubit.requestLocationAndLoad,
          ),
        _ => MessageView(
            picture: Image.asset(
              AppAssets.location,
              width: 220,
              excludeFromSemantics: true,
            ),
            title: l10n.nearbyPermissionTitle,
            message: l10n.nearbyPermissionDesc,
            actionLabel: l10n.nearbyAllowAccess,
            actionIcon: Icons.near_me_rounded,
            onAction: cubit.requestLocationAndLoad,
          ),
      },
    );
  }
}

class _BlockedLocation extends StatefulWidget {
  const _BlockedLocation({required this.cubit});

  final NearbyCubit cubit;

  @override
  State<_BlockedLocation> createState() => _BlockedLocationState();
}

class _BlockedLocationState extends State<_BlockedLocation> {
  late final AppLifecycleListener _lifecycle;
  bool _wentToSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_wentToSettings) return;
        _wentToSettings = false;
        widget.cubit.requestLocationAndLoad();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MessageView(
        icon: Icons.location_off_outlined,
        title: context.l10n.nearbyPermDenied,
        message: context.l10n.nearbyPermPermanentDenied,
        actionLabel: context.l10n.openSettings,
        onAction: () {
          _wentToSettings = true;
          sl<LocationService>().openSettings();
        },
      );
}

class _Working extends StatelessWidget {
  const _Working(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      );
}
