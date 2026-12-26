import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/auth/session_manager.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/features/auth/presentation/pages/home_page.dart';

/// The start for everybody who is not signed in: an account, or a look
/// around without one.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _showSessionEndNotice());
  }

  void _showSessionEndNotice() {
    if (!mounted) return;
    final reason = sl<SessionManager>().consumeEndReason();
    if (reason != SessionEndReason.expired) return;
    showAppNotification(
      context: context,
      title: context.l10n.errorSessionExpired,
      kind: NoticeKind.info,
    );
  }

  Future<void> _continueAsGuest() async {
    await sl<AuthSessionService>().clearSession();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const HomePage(isGuest: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final picture = Image.asset(
      AppAssets.welcome,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: 'Rahhala',
      color: isDark ? const Color(0x33000000) : null,
      colorBlendMode: isDark ? BlendMode.darken : null,
    );
    final panel = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.authWelcomeSlogan,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => openLogin(context),
                child: Text(l10n.authLogInOrSignUp),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _continueAsGuest,
                child: Text(l10n.authContinueAsGuest),
              ),
            ],
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The sky of the picture is light in both themes.
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth > constraints.maxHeight
                  ? Row(
                      children: [
                        Expanded(child: picture),
                        Expanded(child: SafeArea(child: Center(child: panel))),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(child: picture),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight * 0.6,
                          ),
                          child: SafeArea(top: false, child: panel),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
