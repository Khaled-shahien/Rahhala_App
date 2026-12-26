import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/features/trip_history/data/file_trip_store.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';

import 'trip_fakes.dart';

Trip _trip(String id) => Trip.created(
      id: id,
      plan: samplePlan,
      request: sampleRequest,
      createdAt: DateTime(2026, 12, 26),
    );

void main() {
  late Directory root;
  String? owner;
  late FileTripStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('trips');
    owner = 'mona@example.com';
    store = FileTripStore(directory: () async => root, owner: () => owner);
  });

  tearDown(() => root.delete(recursive: true));

  List<String> files() => root
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path)
      .toList();

  test('trips are still there for a new store, as after a restart', () async {
    await store.save(_trip('a'));
    await store.save(_trip('b/../c'));

    final next = FileTripStore(directory: () async => root, owner: () => owner);
    final trips = await next.loadAll();
    expect(trips.map((trip) => trip.id), unorderedEquals(['a', 'b/../c']));
    expect(await next.load('a'), _trip('a'));
    expect(await next.load('missing'), isNull);
    expect(files().where((path) => path.endsWith('.tmp')), isEmpty);
  });

  test('every account sees only its own trips', () async {
    await store.save(_trip('a'));

    owner = 'omar@example.com';
    expect(await store.loadAll(), isEmpty);
    await store.save(_trip('b'));
    await store.deleteAll();
    expect(await store.loadAll(), isEmpty);

    owner = ' Mona@Example.com ';
    expect((await store.loadAll()).single.id, 'a');
    expect(files().single, isNot(contains('mona')));
  });

  test('a guest has trips too, which nobody else sees', () async {
    await store.save(_trip('of mona'));
    owner = null;
    expect(await store.loadAll(), isEmpty);
    await store.save(_trip('of the guest'));

    final next = FileTripStore(directory: () async => root, owner: () => owner);
    expect((await next.loadAll()).single.id, 'of the guest');
  });

  test('the trips of a guest move to the account at sign-in', () async {
    await store.save(_trip('of mona'));
    owner = null;
    await store.save(_trip('of the guest'));

    owner = 'mona@example.com';
    expect(
      (await store.loadAll()).map((trip) => trip.id),
      unorderedEquals(['of mona', 'of the guest']),
    );
    // The next guest starts with an empty list.
    owner = null;
    expect(await store.loadAll(), isEmpty);
  });

  test('a damaged file does not hide the other trips', () async {
    await store.save(_trip('a'));
    await store.save(_trip('b'));
    final damaged = files().firstWhere((path) => path.endsWith('a.json'));
    File(damaged).writeAsStringSync('{"version": 1, "trip": {"id"');

    expect((await store.loadAll()).single.id, 'b');
    expect(File(damaged).existsSync(), isTrue);
  });

  test('changes made at the same time do not mix', () async {
    await Future.wait([
      for (var i = 0; i < 20; i++)
        store.save(_trip('a').copyWith(numberOfDays: i)),
    ]);
    expect((await store.load('a'))!.numberOfDays, 19);
  });

  test('a change starts from what is stored now', () async {
    await store.save(_trip('1'));
    await Future.wait([
      store.update('1', (t) => t.copyWith(serverId: () => 'server-1')),
      store.update('1', (t) => t.withNewPlan(samplePlan)),
    ]);
    final stored = (await store.load('1'))!;
    expect(stored.serverId, 'server-1');
    expect(stored.previousPlan, samplePlan);
    expect(await store.update('gone', (t) => t), isNull);
    expect(await store.load('gone'), isNull);
  });

  test('a deleted trip is gone', () async {
    await store.save(_trip('a'));
    await store.delete('a');
    await store.delete('a');
    expect(await store.loadAll(), isEmpty);
  });
}
