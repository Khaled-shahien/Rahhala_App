import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/auth/session_manager.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_locale_controller.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/routing/app_router.dart';
import 'package:rahhala_app/core/theme/theme_controller.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/widgets/choice_sheet.dart';
import 'package:rahhala_app/core/widgets/confirm_dialog.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/core/widgets/profile_picture.dart';
import 'package:rahhala_app/core/widgets/tab_header.dart';
import 'package:rahhala_app/features/auth/presentation/pages/reset_password_logged_in_page.dart';
import 'package:rahhala_app/features/profile/domain/profile/profile_cubit.dart';
import 'package:rahhala_app/features/profile/domain/profile/profile_state.dart';
import 'package:rahhala_app/features/profile/presentation/pages/edit_profile_page.dart';

/// The account and the settings of the app. Guests see the settings and the
/// way to an account.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.embedded = false});

  /// Whether the page is a tab of the home page.
  final bool embedded;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileCubit _profile = sl<ProfileCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _profile.fetch());
  }

  @override
  void dispose() {
    _profile.close();
    super.dispose();
  }

  Future<void> _editProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const EditProfilePage()),
    );
    if (mounted) unawaited(_profile.fetch());
  }

  Future<void> _chooseLanguage() async {
    final controller = sl<AppLocaleController>();
    final language = await showChoiceSheet(
      context,
      title: context.l10n.profileLanguage,
      selected: controller.locale.languageCode,
      choices: [
        for (final code in _languages.keys) Choice(code, _languages[code]!),
      ],
    );
    if (language != null) await controller.setLocale(Locale(language));
  }

  Future<void> _chooseAppearance() async {
    final controller = sl<AppThemeController>();
    final mode = await showChoiceSheet(
      context,
      title: context.l10n.profileAppearance,
      selected: controller.themeMode,
      choices: [
        for (final mode in ThemeMode.values)
          Choice(mode, _appearance(mode).$1, icon: _appearance(mode).$2),
      ],
    );
    if (mode != null) await controller.setThemeMode(mode);
  }

  /// Every language in its own words, so that its readers find it.
  static const Map<String, String> _languages = {
    'ar': 'العربية',
    'en': 'English',
  };

  (String, IconData) _appearance(ThemeMode mode) => switch (mode) {
        ThemeMode.system => (
            context.l10n.appearanceSystem,
            Icons.phone_android_rounded,
          ),
        ThemeMode.light => (
            context.l10n.appearanceLight,
            Icons.light_mode_outlined,
          ),
        ThemeMode.dark => (
            context.l10n.appearanceDark,
            Icons.dark_mode_outlined,
          ),
      };

  Future<void> _logOut() async {
    final l10n = context.l10n;
    final isSure = await confirm(
      context,
      title: l10n.profileLogoutConfirm,
      message: l10n.profileLogoutNote,
      actionLabel: l10n.profileLogoutAction,
    );
    if (isSure) await _end(SessionEndReason.logout);
  }

  Future<void> _deleteAccount() async {
    final l10n = context.l10n;
    final isSure = await confirm(
      context,
      title: l10n.profileDeleteAccountConfirm,
      message: l10n.profileDeleteAccountNote,
      actionLabel: l10n.profileDeleteAction,
      isDestructive: true,
    );
    if (isSure && mounted) await _profile.deleteAccount();
  }

  Future<void> _end(SessionEndReason reason) async {
    await sl<SessionManager>().endSession(reason);
    if (mounted) context.go(AppRoutes.welcome);
  }

  void _onStateChanged(BuildContext context, ProfileState state) {
    if (state is ProfileFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.message,
        kind: NoticeKind.error,
      );
    } else if (state is ProfileAccountDeleted) {
      unawaited(_onAccountDeleted());
    }
  }

  Future<void> _onAccountDeleted() async {
    final messenger = ScaffoldMessenger.of(context);
    final title = context.l10n.profileAccountDeleted;
    // The end of a session takes older notices away.
    await _end(SessionEndReason.accountDeleted);
    if (messenger.mounted) showNoticeOn(messenger, title: title);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = BlocConsumer<ProfileCubit, ProfileState>(
      bloc: _profile,
      listener: _onStateChanged,
      builder: (context, state) {
        final isSignedIn = sl<AuthSessionService>().hasToken;
        final isBusy = state is ProfileActionLoading;
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            PageWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.embedded) TabHeader(title: l10n.profileTitle),
                  if (isSignedIn) const _Person() else const _GuestCard(),
                  if (isSignedIn)
                    _Section(
                      title: l10n.profileAccount,
                      children: [
                        _Row(
                          icon: Icons.edit_outlined,
                          title: l10n.profileEdit,
                          onTap: isBusy ? null : _editProfile,
                        ),
                        _Row(
                          icon: Icons.lock_outline_rounded,
                          title: l10n.profileChangePassword,
                          onTap: isBusy
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const ResetPasswordLoggedInPage(),
                                    ),
                                  ),
                        ),
                      ],
                    ),
                  _Section(
                    title: l10n.profilePreferences,
                    children: [
                      ListenableBuilder(
                        listenable: sl<AppLocaleController>(),
                        builder: (context, _) => _Row(
                          icon: Icons.translate_rounded,
                          title: l10n.profileLanguage,
                          value: _languages[
                              sl<AppLocaleController>().locale.languageCode],
                          onTap: _chooseLanguage,
                        ),
                      ),
                      ListenableBuilder(
                        listenable: sl<AppThemeController>(),
                        builder: (context, _) {
                          final mode = sl<AppThemeController>().themeMode;
                          return _Row(
                            icon: Icons.contrast_rounded,
                            title: l10n.profileAppearance,
                            value: _appearance(mode).$1,
                            onTap: _chooseAppearance,
                          );
                        },
                      ),
                      _Row(
                        icon: Icons.description_outlined,
                        title: l10n.profileLicences,
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: 'Rahhala',
                        ),
                      ),
                    ],
                  ),
                  if (isSignedIn)
                    _Section(
                      children: [
                        _Row(
                          icon: Icons.logout_rounded,
                          title: l10n.profileLogout,
                          onTap: isBusy ? null : _logOut,
                        ),
                        _Row(
                          icon: Icons.delete_outline_rounded,
                          title: l10n.profileDeleteAccount,
                          isDestructive: true,
                          isBusy: isBusy,
                          onTap: isBusy ? null : _deleteAccount,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(top: false, child: content),
    );
  }
}

/// Who is signed in. The session keeps the name and the picture, so they are
/// there without a connection too.
class _Person extends StatelessWidget {
  const _Person();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = sl<AuthSessionService>();
    final email = session.email ?? '';
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 8),
      child: Row(
        children: [
          Semantics(
            label: context.l10n.a11yProfilePhoto,
            image: true,
            child: ProfilePicture(url: session.profileImageUrl, radius: 36),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.displayName, style: theme.textTheme.titleLarge),
                if (email.isNotEmpty)
                  Text(
                    isolate(email),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    return Card(
      color: theme.colorScheme.primaryContainer,
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.profileGuestTitle,
              style: theme.textTheme.titleLarge?.copyWith(color: ink),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.profileGuestMessage,
              style: theme.textTheme.bodyLarge?.copyWith(color: ink),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => openLogin(context),
              child: Text(l10n.authLogInOrSignUp),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
              child: Semantics(
                header: true,
                child: Text(title!, style: theme.textTheme.titleMedium),
              ),
            ),
          Card(
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) const Divider(indent: 56),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
    this.isDestructive = false,
    this.isBusy = false,
  });

  final IconData icon;
  final String title;
  final String? value;
  final bool isDestructive;
  final bool isBusy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Theme.of(context).colorScheme.error : null;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: color == null ? null : TextStyle(color: color)),
      subtitle: value == null ? null : Text(value!),
      trailing: isBusy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : null,
      onTap: onTap,
    );
  }
}
