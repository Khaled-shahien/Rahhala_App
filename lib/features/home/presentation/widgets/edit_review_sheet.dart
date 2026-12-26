import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/home/presentation/widgets/rating_stars.dart';

/// Changes the stars and the words of a review.
class EditReviewSheet extends StatefulWidget {
  const EditReviewSheet({
    super.key,
    required this.initialComment,
    required this.initialRating,
    required this.onSubmit,
  });

  final String initialComment;
  final double initialRating;
  final void Function(String comment, int rating) onSubmit;

  @override
  State<EditReviewSheet> createState() => _EditReviewSheetState();
}

class _EditReviewSheetState extends State<EditReviewSheet> {
  late final TextEditingController _comment =
      TextEditingController(text: widget.initialComment);
  late int _rating = widget.initialRating.round();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.reviewEditTitle, style: theme.textTheme.titleLarge),
          RatingInput(
            rating: _rating,
            onChanged: (rating) => setState(() => _rating = rating),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _comment,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.reviewUpdateHint),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ValueListenableBuilder(
              valueListenable: _comment,
              builder: (context, value, _) => FilledButton(
                onPressed: _rating == 0 || value.text.trim().isEmpty
                    ? null
                    : () => widget.onSubmit(value.text.trim(), _rating),
                child: Text(l10n.reviewUpdate),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
