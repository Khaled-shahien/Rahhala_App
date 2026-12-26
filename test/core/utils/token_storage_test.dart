import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/utils/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockSecureStorage secure;
  late Map<String, String> values;
  late SharedPreferences prefs;

  /// Keys of the phone that no longer work.
  var isBroken = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    secure = _MockSecureStorage();
    values = {};
    isBroken = false;
    void check() {
      if (isBroken) throw PlatformException(code: 'BadPaddingException');
    }

    when(() => secure.read(key: any(named: 'key'))).thenAnswer((call) async {
      check();
      return values[call.namedArguments[#key]];
    });
    when(
      () => secure.write(key: any(named: 'key'), value: any(named: 'value')),
    ).thenAnswer((call) async {
      check();
      values[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    when(() => secure.delete(key: any(named: 'key'))).thenAnswer((call) async {
      check();
      values.remove(call.namedArguments[#key]);
    });
    when(() => secure.deleteAll()).thenAnswer((_) async {
      values.clear();
      isBroken = false;
    });
  });

  TokenStorage create() =>
      TokenStorage(secureStorage: secure, legacyPrefs: prefs);

  test('a session written by the previous version still opens', () async {
    values = {'auth_token': 'abc', 'email': 'mona@example.com'};
    final storage = create();
    await storage.initialize();
    expect(storage.token, 'abc');
    expect(storage.email, 'mona@example.com');
  });

  test('a session in the old plain preferences moves to the safe place',
      () async {
    SharedPreferences.setMockInitialValues({'auth_token': 'old'});
    prefs = await SharedPreferences.getInstance();
    final storage = create();
    await storage.initialize();
    expect(storage.token, 'old');
    expect(values['auth_token'], 'old');
    expect(prefs.getString('auth_token'), isNull);
  });

  test('unreadable storage opens the app signed out', () async {
    values = {'auth_token': 'abc'};
    isBroken = true;
    final storage = create();
    await storage.initialize();
    expect(storage.hasToken, isFalse);

    // Signing in works again.
    await storage.setToken('new');
    expect(storage.token, 'new');
    expect(values, {'auth_token': 'new'});
  });

  test('signing out always ends the session', () async {
    final storage = create();
    await storage.initialize();
    await storage.setToken('abc');
    isBroken = true;
    await storage.clearAll();
    expect(storage.hasToken, isFalse);
    expect(values, isEmpty);
  });
}
