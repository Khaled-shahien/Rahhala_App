import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/services/image_picker_service.dart';
import 'package:rahhala_app/features/auth/domain/entities/success_message.dart';
import 'package:rahhala_app/features/profile/domain/edit_profile/edit_profile_cubit.dart';
import 'package:rahhala_app/features/profile/domain/edit_profile/edit_profile_state.dart';
import 'package:rahhala_app/features/profile/domain/entities/user_details.dart';
import 'package:rahhala_app/features/profile/domain/repositories/user_repository.dart';
import 'package:rahhala_app/features/profile/domain/usecases/profile_photo_upload_use_case.dart';

class _MockUserRepo extends Mock implements UserRepo {}

class _MockImagePickerService extends Mock implements ImagePickerService {}

class _MockProfilePhotoUploadUseCase extends Mock
    implements ProfilePhotoUploadUseCase {}

class _FakeAuthSessionService implements AuthSessionService {
  @override
  String? token;
  @override
  String? username;
  @override
  String? email = 'user@rahhala.com';
  @override
  String? fullName = 'Session User';
  @override
  String? profileImageUrl;

  @override
  bool get hasToken => token != null;

  @override
  String get displayName => fullName ?? 'User';

  @override
  CurrentUserBasicInfo get currentUser => CurrentUserBasicInfo(
        username: username,
        email: email,
        fullName: fullName,
        profileImageUrl: profileImageUrl,
      );

  @override
  Future<void> saveSession({
    String? token,
    String? username,
    String? email,
    String? fullName,
    String? profileImageUrl,
  }) async {
    this.token = token ?? this.token;
    this.username = username ?? this.username;
    this.email = email ?? this.email;
    this.fullName = fullName ?? this.fullName;
    this.profileImageUrl = profileImageUrl ?? this.profileImageUrl;
  }

  @override
  Future<void> clearSession() async {}

  @override
  Future<void> logout() async {}
}

void main() {
  late _MockUserRepo repo;
  late _MockImagePickerService imagePickerService;
  late _MockProfilePhotoUploadUseCase uploadUseCase;
  late _FakeAuthSessionService authSessionService;

  setUpAll(() {
    registerFallbackValue(File('fallback.jpg'));
  });

  setUp(() {
    repo = _MockUserRepo();
    imagePickerService = _MockImagePickerService();
    uploadUseCase = _MockProfilePhotoUploadUseCase();
    authSessionService = _FakeAuthSessionService();
  });

  EditProfileCubit buildCubit() => EditProfileCubit(
        repo: repo,
        profilePhotoUploadUseCase: uploadUseCase,
        imagePickerService: imagePickerService,
        authSessionService: authSessionService,
      );

  blocTest<EditProfileCubit, EditProfileState>(
    'loads details into form data',
    build: () {
      when(() => repo.getDetails()).thenAnswer(
        (_) async => const Right(
          UserModelDetails(
            id: '1',
            firstName: 'Rah',
            lastName: 'Hala',
            fullName: 'Rah Hala',
            email: 'profile@rahhala.com',
            gender: 'female',
          ),
        ),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.loadInitialProfile(),
    expect: () => [
      isA<EditProfileLoading>(),
      isA<EditProfileInitial>().having(
        (state) => state.formData?.fullName,
        'fullName',
        'Rah Hala',
      ),
    ],
  );

  blocTest<EditProfileCubit, EditProfileState>(
    'emits photo selected, uploading, then success',
    build: () {
      when(
        () => imagePickerService.pickImage(
          source: AppImageSource.gallery,
          imageQuality: any(named: 'imageQuality'),
          maxWidth: any(named: 'maxWidth'),
          maxHeight: any(named: 'maxHeight'),
        ),
      ).thenAnswer((_) async => File('avatar.jpg'));
      when(() => uploadUseCase(any())).thenAnswer(
        (_) async => Right(
          ProfilePhotoUploadResult(
            message: SuccessMessageModel(message: 'Uploaded'),
            profileImageUrl: 'https://example.com/avatar.jpg',
          ),
        ),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.pickAndUploadPhoto(AppImageSource.gallery),
    expect: () => [
      isA<EditProfilePhotoSelected>(),
      isA<EditProfileUploading>(),
      isA<EditProfileSuccess>().having(
        (state) => state.formData?.profileImageUrl,
        'profileImageUrl',
        'https://example.com/avatar.jpg',
      ),
    ],
  );

  blocTest<EditProfileCubit, EditProfileState>(
    'emits error when upload use case fails',
    build: () {
      when(
        () => imagePickerService.pickImage(
          source: AppImageSource.camera,
          imageQuality: any(named: 'imageQuality'),
          maxWidth: any(named: 'maxWidth'),
          maxHeight: any(named: 'maxHeight'),
        ),
      ).thenAnswer((_) async => File('avatar.jpg'));
      when(() => uploadUseCase(any())).thenAnswer(
        (_) async => const Left(ServerFailure(message: 'Upload failed')),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.pickAndUploadPhoto(AppImageSource.camera),
    expect: () => [
      isA<EditProfilePhotoSelected>(),
      isA<EditProfileUploading>(),
      isA<EditProfileError>().having(
        (state) => state.message,
        'message',
        'Upload failed',
      ),
    ],
  );

  test('a failed load opens no form that could overwrite the profile',
      () async {
    when(() => repo.getDetails()).thenAnswer(
      (_) async => const Left(ServerFailure(message: 'No connection')),
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.loadInitialProfile();
    expect(cubit.state, const EditProfileLoadFailed('No connection'));
  });

  test('a missing birth date is neither invented nor sent', () async {
    when(() => repo.getDetails()).thenAnswer(
      (_) async => const Right(
        UserModelDetails(
          id: '1',
          firstName: 'Mona',
          lastName: 'Adel',
          fullName: 'Mona Adel',
          email: 'mona@example.com',
        ),
      ),
    );
    when(
      () => repo.editProfile(
        fullName: any(named: 'fullName'),
        phoneNumber: any(named: 'phoneNumber'),
        country: any(named: 'country'),
        birthDate: any(named: 'birthDate'),
        gender: any(named: 'gender'),
      ),
    ).thenAnswer((_) async => Right(SuccessMessageModel(message: 'ok')));
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.loadInitialProfile();
    final form = cubit.state.formData!;
    expect(form.birthDate, isEmpty);

    await cubit.save(
      fullName: form.fullName,
      phoneNumber: '01000000000',
      country: 'Egypt',
      dob: form.birthDate,
      gender: form.gender,
    );
    verify(
      () => repo.editProfile(
        fullName: 'Mona Adel',
        phoneNumber: '01000000000',
        country: 'Egypt',
        birthDate: null,
        gender: null,
      ),
    ).called(1);
  });

  test('leaving while the profile loads does not throw', () async {
    final answer = Completer<Either<Failure, UserModelDetails>>();
    when(() => repo.getDetails()).thenAnswer((_) => answer.future);
    final cubit = buildCubit();
    final loading = cubit.loadInitialProfile();
    await cubit.close();
    answer.complete(const Left(ServerFailure(message: 'late')));
    await loading;
  });
}
