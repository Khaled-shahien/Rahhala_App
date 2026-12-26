import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/app_validators.dart';
import 'package:rahhala_app/core/utils/western_digits.dart';
import 'package:rahhala_app/core/widgets/choice_sheet.dart';
import 'package:rahhala_app/core/widgets/confirm_dialog.dart';
import 'package:rahhala_app/core/widgets/country_picker_sheet.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/core/widgets/photo_source_sheet.dart';
import 'package:rahhala_app/core/widgets/profile_picture.dart';
import 'package:rahhala_app/features/profile/domain/edit_profile/edit_profile_cubit.dart';
import 'package:rahhala_app/features/profile/domain/edit_profile/edit_profile_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _birthDateLabel = TextEditingController();
  final _genderLabel = TextEditingController();
  final _countryLabel = TextEditingController();

  /// What the server knows. Null until it has answered.
  EditProfileFormData? _stored;

  /// The answers as the server stores them, not as they are shown.
  String _birthDate = '';
  String _gender = '';
  String _country = '';
  String? _photoUrl;

  /// Set once the changes are saved, so that leaving asks nothing.
  bool _isDone = false;

  bool get _hasChanges {
    final stored = _stored;
    return stored != null &&
        !_isDone &&
        (_name.text.trim() != stored.fullName ||
            _phone.text.trim() != stored.phoneNumber ||
            _birthDate != stored.birthDate ||
            _gender != stored.gender ||
            _country != stored.country);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _birthDateLabel.dispose();
    _genderLabel.dispose();
    _countryLabel.dispose();
    super.dispose();
  }

  void _show(EditProfileFormData data) {
    if (_stored != null) return;
    setState(() {
      _stored = data;
      _name.text = data.fullName;
      _email.text = data.email;
      _phone.text = data.phoneNumber;
      _photoUrl = data.profileImageUrl;
      _setBirthDate(data.birthDate);
      _setGender(data.gender);
      _setCountry(data.country);
    });
  }

  void _setBirthDate(String value) {
    _birthDate = value;
    final date = DateTime.tryParse(value);
    _birthDateLabel.text = date == null
        ? value
        : MaterialLocalizations.of(context).formatCompactDate(date);
  }

  void _setGender(String value) {
    _gender = value;
    final l10n = context.l10n;
    _genderLabel.text = switch (value) {
      'Male' => l10n.editProfileGenderMale,
      'Female' => l10n.editProfileGenderFemale,
      'Other' => l10n.editProfileGenderOther,
      _ => value,
    };
  }

  void _setCountry(String value) {
    _country = value;
    _countryLabel.text = value.isEmpty ? '' : countryName(context, value);
  }

  Future<void> _chooseBirthDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_birthDate) ??
          DateTime(today.year - 18, today.month, today.day),
      firstDate: DateTime(1900),
      lastDate: today,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (date == null || !mounted) return;
    String pad(int number) => number.toString().padLeft(2, '0');
    setState(
      () => _setBirthDate('${date.year}-${pad(date.month)}-${pad(date.day)}'),
    );
  }

  Future<void> _chooseGender() async {
    final l10n = context.l10n;
    final gender = await showChoiceSheet(
      context,
      title: l10n.editProfileGender,
      selected: _gender,
      choices: [
        Choice('Male', l10n.editProfileGenderMale),
        Choice('Female', l10n.editProfileGenderFemale),
        Choice('Other', l10n.editProfileGenderOther),
      ],
    );
    if (gender != null && mounted) setState(() => _setGender(gender));
  }

  void _chooseCountry() => showCountrySheet(
        context,
        onSelected: (country) => setState(() => _setCountry(country.name)),
      );

  Future<void> _choosePhoto(BuildContext context) async {
    final cubit = context.read<EditProfileCubit>();
    final source = await showPhotoSourceSheet(context);
    if (source != null && !cubit.isClosed) {
      await cubit.pickAndUploadPhoto(source);
    }
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().save(
          fullName: _name.text.trim(),
          phoneNumber: _phone.text.trim(),
          country: _country,
          dob: _birthDate,
          gender: _gender,
        );
  }

  Future<void> _askBeforeLeaving() async {
    final l10n = context.l10n;
    final leave = await confirm(
      context,
      title: l10n.editProfileDiscardTitle,
      actionLabel: l10n.editProfileDiscard,
      isDestructive: true,
    );
    if (leave && mounted) Navigator.pop(context);
  }

  void _onStateChanged(BuildContext context, EditProfileState state) {
    final l10n = context.l10n;
    if (state is EditProfileInitial && state.formData != null) {
      _show(state.formData!);
    } else if (state is EditProfileSuccess) {
      final photoUrl = state.formData?.profileImageUrl ?? '';
      setState(() {
        if (photoUrl.isNotEmpty) _photoUrl = photoUrl;
        _isDone = state.shouldClose;
      });
      showAppNotification(
        context: context,
        title:
            state.shouldClose ? l10n.editProfileSaved : l10n.editProfileUpdated,
      );
      if (state.shouldClose) Navigator.pop(context);
    } else if (state is EditProfileError) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.message,
        kind: NoticeKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<EditProfileCubit>()..loadInitialProfile(),
      child: ListenableBuilder(
        listenable: Listenable.merge([_name, _phone]),
        builder: (context, page) => PopScope(
          canPop: !_hasChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _askBeforeLeaving();
          },
          child: page!,
        ),
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.editProfileTitle)),
          body: BlocConsumer<EditProfileCubit, EditProfileState>(
            listener: _onStateChanged,
            builder: (context, state) {
              if (state is EditProfileLoadFailed) {
                return MessageView(
                  icon: Icons.cloud_off_rounded,
                  title: state.message,
                  actionLabel: l10n.commonTryAgain,
                  onAction: context.read<EditProfileCubit>().loadInitialProfile,
                );
              }
              if (_stored == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return _buildForm(
                context,
                isSaving: state is EditProfileLoading,
                isUploading: state is EditProfileUploading,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context, {
    required bool isSaving,
    required bool isUploading,
  }) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: PageWidth(
          maxWidth: 480,
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Photo(
                  url: _photoUrl,
                  isUploading: isUploading,
                  onChange: () => _choosePhoto(context),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _name,
                  label: l10n.editProfileFullName,
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  validator: AppValidators.validateName,
                  autofillHints: const [AutofillHints.name],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _email,
                  label: l10n.editProfileEmail,
                  icon: Icons.mail_outline_rounded,
                  isLatin: true,
                  isEnabled: false,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phone,
                  label: l10n.editProfilePhone,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  inputFormatters: const [DigitsFormatter(allowPlus: true)],
                  validator: AppValidators.validatePhone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  isLatin: true,
                ),
                const SizedBox(height: 16),
                PickerField(
                  controller: _countryLabel,
                  label: l10n.editProfileCountry,
                  hint: l10n.editProfileCountryHint,
                  icon: Icons.public_rounded,
                  validator: AppValidators.validateCountry,
                  onTap: _chooseCountry,
                ),
                const SizedBox(height: 16),
                PickerField(
                  controller: _birthDateLabel,
                  label: l10n.editProfileBirthDate,
                  hint: l10n.editProfileBirthDateHint,
                  icon: Icons.cake_outlined,
                  onTap: _chooseBirthDate,
                ),
                const SizedBox(height: 16),
                PickerField(
                  controller: _genderLabel,
                  label: l10n.editProfileGender,
                  hint: l10n.editProfileGenderHint,
                  icon: Icons.badge_outlined,
                  onTap: _chooseGender,
                ),
                const SizedBox(height: 28),
                SubmitButton(
                  label: l10n.editProfileSaveChanges,
                  busyLabel: l10n.editProfileSaving,
                  isBusy: isSaving,
                  onPressed: () => _save(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.url,
    required this.isUploading,
    required this.onChange,
  });

  final String? url;
  final bool isUploading;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ProfilePicture(url: url, radius: 52),
              if (isUploading) const CircularProgressIndicator(),
            ],
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: isUploading ? null : onChange,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(context.l10n.editProfileChangePhoto),
          ),
        ],
      );
}
