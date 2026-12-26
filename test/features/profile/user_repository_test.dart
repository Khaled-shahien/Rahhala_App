import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/profile/data/repositories/user_repository_impl.dart';

import '../trips/trip_fakes.dart';

void main() {
  test('reads the profile, also inside "data"', () async {
    final api = FakeApi((_, __, ___) => {
          'data': {'firstName': 'Mona', 'email': 'mona@example.com'},
        });
    final result = await UserRepoImpl(api: api).getDetails();
    expect(result.fold((_) => null, (d) => d.fullName), 'Mona');
  });

  for (final answer in <Object?>[
    '<html>Bad gateway</html>',
    '',
    null,
    {'success': false, 'message': 'Try again'},
  ]) {
    test('an answer without a profile is an error: $answer', () async {
      final api = FakeApi((_, __, ___) => answer);
      final result = await UserRepoImpl(api: api).getDetails();
      expect(
        result.fold((failure) => failure.type, (_) => null),
        FailureType.parsing,
      );
    });
  }
}
