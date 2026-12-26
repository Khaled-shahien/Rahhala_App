import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/core/widgets/login_prompt.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/review_cubit.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';

/// The form for a new review, or the way to sign in for a guest.
class SubmitReview extends StatefulWidget {
  const SubmitReview({super.key, required this.placeId});

  final String placeId;

  @override
  State<SubmitReview> createState() => _SubmitReviewState();
}

class _SubmitReviewState extends State<SubmitReview> {
  final TextEditingController _comment = TextEditingController();
  int _rating = 0;

  /// What is missing, shown next to the form instead of in a message that
  /// goes away.
  String? _ratingError;
  String? _commentError;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final comment = _comment.text.trim();
    setState(() {
      _ratingError = _rating == 0 ? l10n.reviewSelectRating : null;
      _commentError = comment.isEmpty ? l10n.reviewEnterComment : null;
    });
    if (_ratingError != null || _commentError != null) return;
    closeKeyboard();
    context.read<ReviewCubit>().submitReview(widget.placeId, comment, _rating);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (!sl<AuthSessionService>().hasToken) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.reviewLoginRequired, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => openLogin(context),
                child: Text(l10n.commonLogin),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocConsumer<ReviewCubit, ReviewState>(
          listenWhen: (_, state) =>
              state is ReviewSuccess && state.action == ReviewAction.add,
          listener: (context, _) => setState(() {
            _rating = 0;
            _comment.clear();
          }),
          builder: (context, state) {
            final isSending = state is ReviewActionLoading;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reviewSubmitTitle,
                    style: theme.textTheme.titleMedium),
                RatingInput(
                  rating: _rating,
                  onChanged: (rating) => setState(() {
                    _rating = rating;
                    _ratingError = null;
                  }),
                ),
                if (_ratingError case final error?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      error,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 4),
                TextField(
                  controller: _comment,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: l10n.reviewHint,
                    errorText: _commentError,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isSending ? null : _submit,
                    child: Text(
                        isSending ? l10n.reviewSending : l10n.reviewSubmit),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
