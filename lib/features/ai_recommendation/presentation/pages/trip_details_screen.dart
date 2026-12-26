import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/widgets/confirm_dialog.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/core/widgets/picture_app_bar.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_day_card.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_notes.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_summary.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_dates.dart';
import 'package:rahhala_app/features/trip_history/presentation/trip_texts.dart';
import 'package:share_plus/share_plus.dart';

/// A plan day by day, new or saved.
class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<TripPlanCubit>(param1: trip);
        unawaited(cubit.load());
        return cubit;
      },
      child: const TripDetailsView(),
    );
  }
}

enum _MenuAction { newVersion, previousVersion }

class TripDetailsView extends StatelessWidget {
  const TripDetailsView({super.key});

  void _onNotice(BuildContext context, TripNotice notice) {
    final l10n = context.l10n;
    // The notice stays when this page is closed.
    final cubit = context.read<TripPlanCubit>();
    switch (notice.kind) {
      case TripNoticeKind.failed:
        unawaited(HapticFeedback.mediumImpact());
        showAppNotification(
          context: context,
          title: l10n.commonError,
          message: notice.message ?? l10n.commonUnknownError,
          kind: NoticeKind.error,
        );
      case TripNoticeKind.saved:
        showAppNotification(context: context, title: l10n.tripDetailsSaved);
      case TripNoticeKind.regenerated:
        showAppNotification(
          context: context,
          title: l10n.tripDetailsRegenerated,
          actionLabel: l10n.commonUndo,
          onAction: () => unawaited(cubit.undoRegenerate()),
        );
    }
  }

  Future<void> _onMenu(BuildContext context, _MenuAction action) async {
    final cubit = context.read<TripPlanCubit>();
    if (action == _MenuAction.previousVersion) return cubit.undoRegenerate();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final isSure = await confirm(
      context,
      title: l10n.tripDetailsRegenerateTitle,
      message: l10n.tripDetailsRegenerateBody,
      actionLabel: l10n.tripDetailsRegenerate,
    );
    if (!isSure || cubit.isClosed) return;
    final result = await cubit.regenerate();
    // An open page tells it itself. This is for a page that was left.
    if (result == null || !cubit.isClosed || !messenger.mounted) return;
    final hasFailed = result.notice?.kind == TripNoticeKind.failed;
    showNoticeOn(
      messenger,
      title: hasFailed ? l10n.commonError : l10n.tripDetailsRegenerated,
      message:
          hasFailed ? result.notice?.message : result.trip.plan.destination,
      kind: hasFailed ? NoticeKind.error : NoticeKind.success,
      actionLabel: hasFailed ? null : l10n.tripOpen,
      onAction: hasFailed
          ? null
          : () => unawaited(navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => TripDetailsScreen(trip: result.trip),
                ),
              )),
    );
  }

  static Future<void> _share(BuildContext context, Trip trip) async {
    // A tablet shows the share sheet next to the button.
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      text: tripAsText(context, trip),
      subject: trip.plan.destination,
      sharePositionOrigin:
          box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TripPlanCubit, TripPlanState>(
      listenWhen: (before, now) =>
          now.notice != null && now.notice != before.notice,
      listener: (context, state) => _onNotice(context, state.notice!),
      builder: (context, state) {
        final trip = state.trip;
        return Scaffold(
          bottomNavigationBar: trip.hasDays && trip.canBeSavedToAccount
              ? _SaveBar(isSaving: state.isSaving)
              : null,
          body: CustomScrollView(
            slivers: [
              PictureAppBar(
                imageUrl: trip.plan.countryImage,
                expandedHeight: 230,
                actions: trip.hasDays ? _actions(context, state) : const [],
                bottom: state.isRegenerating ? const _WorkingBar() : null,
              ),
              if (trip.hasDays)
                SliverToBoxAdapter(child: _Plan(trip: trip))
              else ...[
                SliverToBoxAdapter(
                  child: PageWidth(
                    maxWidth: 760,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                      child: TripSummary(trip: trip),
                    ),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: state.loadError == null
                      ? const Center(child: CircularProgressIndicator())
                      : MessageView(
                          icon: Icons.cloud_off_rounded,
                          title: state.loadError!,
                          actionLabel: context.l10n.commonTryAgain,
                          onAction: context.read<TripPlanCubit>().load,
                        ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<Widget> _actions(BuildContext context, TripPlanState state) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final canUndo = state.canUndo;
    return [
      Builder(
        builder: (context) => SurfaceIconButton(
          onPressed: () => unawaited(_share(context, state.trip)),
          tooltip: l10n.tripShare,
          icon: Icon(Icons.adaptive.share_rounded),
        ),
      ),
      if (state.trip.request != null || canUndo)
        PopupMenuButton<_MenuAction>(
          enabled: !state.isRegenerating && !state.isSaving,
          tooltip: l10n.tripMore,
          style: IconButton.styleFrom(
            backgroundColor: colors.surface,
            disabledBackgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
          ),
          onSelected: (action) => unawaited(_onMenu(context, action)),
          itemBuilder: (_) => [
            if (state.trip.request != null)
              PopupMenuItem(
                value: _MenuAction.newVersion,
                child: _MenuRow(
                  icon: Icons.auto_awesome_outlined,
                  label: l10n.tripDetailsRegenerateTitle,
                ),
              ),
            if (canUndo)
              PopupMenuItem(
                value: _MenuAction.previousVersion,
                child: _MenuRow(
                  icon: Icons.undo_rounded,
                  label: l10n.tripDetailsRestorePrevious,
                ),
              ),
          ],
        ),
    ];
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      );
}

/// Shown while another version of the plan is made. The current one can be
/// read meanwhile.
class _WorkingBar extends StatelessWidget implements PreferredSizeWidget {
  const _WorkingBar();

  @override
  Size get preferredSize => const Size.fromHeight(4);

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
        minHeight: 4,
        semanticsLabel: context.l10n.tripMakingNewVersion,
      );
}

class _Plan extends StatelessWidget {
  const _Plan({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TripPlanCubit>();
    final days = trip.plan.days;
    final today = trip.dayOn(DateTime.now()) ?? 0;
    final openDay = today >= 0 && today < days.length ? today : 0;

    return PageWidth(
      maxWidth: 760,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TripSummary(trip: trip),
              const SizedBox(height: 16),
              for (final (index, day) in days.indexed) ...[
                TripDayCard(
                  // Another version of the plan starts with fresh maps.
                  key: ValueKey((index, day)),
                  trip: trip,
                  index: index,
                  isInitiallyOpen: index == openDay,
                  onStopChanged: (stop, {required isVisited}) =>
                      unawaited(cubit.changeCompanion(
                    (companion) => companion.withStop(
                      index,
                      stop,
                      isVisited: isVisited,
                    ),
                  )),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 4),
              TripNotes(plan: trip.plan),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps the plan in the account, so that it is on every phone.
class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.isSaving});

  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isGuest = !sl<AuthSessionService>().hasToken;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: PageWidthBar(
          child: isGuest
              ? OutlinedButton.icon(
                  onPressed: () => openLogin(context),
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: Text(l10n.tripLoginToSave),
                )
              : FilledButton.icon(
                  onPressed: isSaving
                      ? null
                      : () => unawaited(context.read<TripPlanCubit>().save()),
                  icon: isSaving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    isSaving ? l10n.tripDetailsSaving : l10n.tripDetailsSave,
                  ),
                ),
        ),
      ),
    );
  }
}
