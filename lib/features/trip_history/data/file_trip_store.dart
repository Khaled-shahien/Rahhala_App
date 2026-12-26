import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_store.dart';

/// Keeps every trip in a JSON file of its own, in a folder per account.
///
/// The folder stays when a session ends, because it can hold plans that are
/// nowhere else: they are back after the next sign-in, and another person who
/// signs in on this phone gets a folder of their own.
class FileTripStore implements TripStore {
  FileTripStore({
    required Future<Directory> Function() directory,
    required String? Function() owner,
  })  : _directory = directory,
        _owner = owner;

  static const int _version = 1;

  final Future<Directory> Function() _directory;
  final String? Function() _owner;

  /// Writes run one after the other, so that two changes of a trip cannot mix.
  Future<void> _lastWrite = Future.value();

  /// The folder of the account that is signed in, or null without one.
  Future<Directory?> _folder() async {
    final owner = _owner()?.trim() ?? '';
    if (owner.isEmpty) return null;
    final root = await _directory();
    return Directory('${root.path}/trips/${ownerKey(owner)}');
  }

  File _file(Directory folder, String id) =>
      File('${folder.path}/${Uri.encodeComponent(id)}.json');

  @override
  Future<List<Trip>> loadAll() async {
    await _lastWrite;
    final folder = await _folder();
    if (folder == null || !folder.existsSync()) return const [];
    final trips = <Trip>[];
    await for (final entry in folder.list()) {
      if (entry is! File || !entry.path.endsWith('.json')) continue;
      final trip = await _read(entry);
      if (trip != null) trips.add(trip);
    }
    return trips;
  }

  @override
  Future<Trip?> load(String id) async {
    await _lastWrite;
    final folder = await _folder();
    if (folder == null) return null;
    final file = _file(folder, id);
    return file.existsSync() ? _read(file) : null;
  }

  /// A file that cannot be read is left alone and reported. It must not hide
  /// the other trips.
  Future<Trip?> _read(File file) async {
    try {
      final json = readMap(jsonDecode(await file.readAsString()));
      final trip = Trip.fromJson(readMap(json['trip']));
      return trip.id.isEmpty ? null : trip;
    } on Object catch (error, stackTrace) {
      AppErrorReporter.record(
        'FileTripStore: a stored trip could not be read',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  @override
  Future<void> save(Trip trip) => _write((folder) async {
        await folder.create(recursive: true);
        await _replace(_file(folder, trip.id), trip);
      });

  @override
  Future<Trip?> update(String id, Trip Function(Trip stored) change) async {
    Trip? changed;
    await _write((folder) async {
      final file = _file(folder, id);
      final stored = file.existsSync() ? await _read(file) : null;
      if (stored == null) return;
      final next = change(stored);
      if (next != stored) await _replace(file, next);
      changed = next;
    });
    return changed;
  }

  /// The old file stays until the new one is complete.
  Future<void> _replace(File file, Trip trip) async {
    final next = File('${file.path}.tmp');
    await next.writeAsString(
      jsonEncode({'version': _version, 'trip': trip.toJson()}),
      flush: true,
    );
    await next.rename(file.path);
  }

  @override
  Future<void> delete(String id) => _write((folder) async {
        final file = _file(folder, id);
        if (file.existsSync()) await file.delete();
      });

  @override
  Future<void> deleteAll() => _write((folder) async {
        if (folder.existsSync()) await folder.delete(recursive: true);
      });

  Future<void> _write(Future<void> Function(Directory folder) action) async {
    // The account is read now: it may be another one when the turn comes.
    final nextFolder = _folder();
    final previous = _lastWrite;
    final done = Completer<void>();
    _lastWrite = done.future;
    try {
      await previous;
      final folder = await nextFolder;
      if (folder != null) await action(folder);
    } finally {
      done.complete();
    }
  }

  /// A short name for the folder of [owner] that does not show the e-mail
  /// address (FNV-1a, 32 bits, twice with different starts).
  static String ownerKey(String owner) {
    String hash(int seed) {
      var value = seed;
      for (final byte in utf8.encode(owner.trim().toLowerCase())) {
        value = ((value ^ byte) * 0x01000193) & 0xffffffff;
      }
      return value.toRadixString(16).padLeft(8, '0');
    }

    return '${hash(0x811c9dc5)}${hash(0x1234567)}';
  }
}
