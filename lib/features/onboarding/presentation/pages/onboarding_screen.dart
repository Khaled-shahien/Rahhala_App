import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/routing/app_router.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';

/// What the app does, in three short pages. The picture is the one of the
/// welcome page, and the view travels down its road with every page.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next(BuildContext context, {required bool isLast}) {
    if (isLast) {
      context.read<OnboardingCubit>().completeOnboarding();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(_pages.page!.round() + 1);
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final texts = [
      (l10n.onboardingTitle1, l10n.onboardingDesc1),
      (l10n.onboardingTitle2, l10n.onboardingDesc2),
      (l10n.onboardingTitle3, l10n.onboardingDesc3),
    ];

    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state.isCompleted) {
          context.go(AppRoutes.welcome);
        } else if (state.errorMessage case final message?) {
          showAppNotification(
            context: context,
            title: message,
            kind: NoticeKind.error,
          );
        }
      },
      builder: (context, state) {
        final isLast = state.currentPage == texts.length - 1;
        final scenery = _Scenery(pages: _pages, pageCount: texts.length);
        final panel = Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: context.read<OnboardingCubit>().pageChanged,
                children: [
                  for (final (title, description) in texts)
                    _PageText(title: title, description: description),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 20),
              child: Column(
                children: [
                  _Dots(count: texts.length, current: state.currentPage),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (!isLast)
                        TextButton(
                          onPressed: state.isCompleting
                              ? null
                              : context
                                  .read<OnboardingCubit>()
                                  .completeOnboarding,
                          child: Text(l10n.onboardingSkip),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: state.isCompleting
                              ? null
                              : () => _next(context, isLast: isLast),
                          child: Text(
                            isLast ? l10n.onboardingStart : l10n.onboardingNext,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );

        return Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > constraints.maxHeight;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                children: [
                  Expanded(flex: 5, child: scenery),
                  Expanded(
                    flex: 5,
                    child: SafeArea(top: isWide, child: panel),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _PageText extends StatelessWidget {
  const _PageText({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var page = 0; page < count; page++)
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: page == current ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: page == current ? colors.primary : colors.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

/// The part of the welcome picture below its lettering. It moves down the
/// road while the pages are swiped.
class _Scenery extends StatelessWidget {
  const _Scenery({required this.pages, required this.pageCount});

  final PageController pages;
  final int pageCount;

  /// Height of the picture for its width, and where the lettering ends.
  static const double _ratio = 1280 / 646;
  static const double _letteringEnd = 0.31;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(
          constraints.maxWidth,
          constraints.maxHeight / (_ratio * (1 - _letteringEnd)),
        );
        final height = width * _ratio;
        final top = height * _letteringEnd;
        final way = math.max(0, height - top - constraints.maxHeight);

        return ClipRect(
          child: AnimatedBuilder(
            animation: pages,
            builder: (context, picture) {
              final page =
                  pages.hasClients && pages.position.hasContentDimensions
                      ? pages.page ?? 0
                      : 0;
              final progress =
                  (page / math.max(1, pageCount - 1)).clamp(0.0, 1.0);
              return OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: width,
                maxWidth: width,
                minHeight: height,
                maxHeight: height,
                child: Transform.translate(
                  offset: Offset(0, -(top + way * progress)),
                  child: picture,
                ),
              );
            },
            child: Image.asset(
              AppAssets.welcome,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
              color: isDark ? const Color(0x33000000) : null,
              colorBlendMode: isDark ? BlendMode.darken : null,
            ),
          ),
        );
      },
    );
  }
}
