// A small stand-in for the Rahhala backends, so that the app can be run,
// tried and photographed without an account and without touching real data.
//
//   dart run tool/mock_api.dart [--port=5005] [--delay=300] [--ai-delay=2500]
//   flutter run --flavor development \
//     --dart-define-from-file=config/local.json
//
// Everything is sample data kept in memory: any e-mail and password sign in,
// the reset code is always 123456, and a restart brings back the start state.
//
// POST /_mock {"fail": "/api/Home", "status": 500} makes matching requests
// fail; POST /_mock {"fail": ""} stops that. {"delay": 4000} slows replies and
// {"numbers": true} sends plan costs as numbers, as a language model may do.
// {"config": {"maintenance": true}} is what the app reads when it starts.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

late int _delay;
late int _aiDelay;
String _failing = '';
int _failStatus = 500;
bool _numbers = false;
Map<String, dynamic> _config = {};

late Map<String, dynamic> _user;
late Map<String, List<Map<String, dynamic>>> _reviews;
late Set<String> _favourites;
late List<Map<String, dynamic>> _trips;
int _nextId = 100;

Future<void> main(List<String> args) async {
  int option(String name, int fallback) {
    final match = args.where((a) => a.startsWith('--$name=')).firstOrNull;
    return match == null ? fallback : int.parse(match.split('=').last);
  }

  _delay = option('delay', 300);
  _aiDelay = option('ai-delay', 2500);
  _reset();

  final server =
      await HttpServer.bind(InternetAddress.anyIPv4, option('port', 5005));
  stdout.writeln('Rahhala mock API on http://localhost:${server.port}');
  await for (final request in server) {
    _handle(request).catchError((Object error) {
      stderr.writeln('${request.uri}: $error');
      request.response.statusCode = 500;
      return request.response.close();
    });
  }
}

void _reset() {
  _user = {
    'id': 'u1',
    'firstName': 'Mona',
    'lastName': 'Adel',
    'email': 'mona@example.com',
    'phoneNumber': '+201000000000',
    'country': 'Egypt',
    'gender': 'Female',
    'birthofdate': '1996-04-12T00:00:00',
    'profileImageUrl': null,
    'createdAt': '2026-03-02T10:00:00',
  };
  _reviews = {
    'luxor': [
      _review('r1', 'Omar Nabil', 'u2', 5,
          'The Valley of the Kings early in the morning, before the heat.', 3),
      _review('r2', 'Mona Adel', 'u1', 4,
          'Two days were enough for both banks of the Nile.', 9),
      _review('r3', 'Layla Hassan', 'u3', 5,
          'رحلة البالون وقت الشروق لا تُنسى.', 20),
    ],
  };
  _favourites = {'luxor', 'aswan'};
  _trips = [
    _storedTrip('trip-1', _plan('Egypt', 3), 'winter', '10000',
        ['Historical sites', 'Nature'], 12),
    _storedTrip('trip-2', _plan('Turkey', 2), 'spring', '20000',
        ['Shopping', 'Hidden gems'], 40),
  ];
}

Map<String, dynamic> _review(String id, String user, String userId, int rating,
        String comment, int daysAgo) =>
    {
      'id': id,
      'userName': user,
      'userId': userId,
      'comment': comment,
      'rating': rating,
      'createdAt':
          DateTime.now().subtract(Duration(days: daysAgo)).toIso8601String(),
      'userImageUrl': null,
    };

const _places = <String, List<String>>{
  'luxor': [
    'Luxor',
    'Egypt',
    'luxor.jpg',
    'A city on the Nile built over ancient Thebes. The Karnak and Luxor '
        'temples stand on the east bank, the Valley of the Kings on the west.',
  ],
  'aswan': [
    'Aswan',
    'Egypt',
    'aswan.jpg',
    'A quiet city in the south of Egypt with granite islands in the Nile, '
        'the Philae temple and colourful Nubian villages.',
  ],
  'dahab': [
    'Dahab',
    'Egypt',
    'dahab.jpg',
    'A small town on the Gulf of Aqaba, known for diving, wind surfing and '
        'evenings by the sea.',
  ],
  'hurghada': [
    'Hurghada',
    'Egypt',
    'hurghada.jpg',
    'A Red Sea resort with coral reefs and boat trips to nearby islands.',
  ],
  'siwa': [
    'Siwa',
    'Egypt',
    'siwa.jpg',
    'An oasis in the Western Desert with salt lakes, palm groves and springs.',
  ],
  'hvar': [
    'Hvar',
    'Croatia',
    'hvar.jpg',
    'An island in the Adriatic Sea with a harbour, a fortress and lavender '
        'fields.',
  ],
  'madrid': [
    'Madrid',
    'Spain',
    'madrid.jpg',
    'The capital of Spain. The temple of Debod, a gift from Egypt, stands in '
        'one of its parks.',
  ],
  'sharm': [
    'Sharm El Sheikh',
    'Egypt',
    'sharm.jpg',
    'A resort at the southern tip of Sinai next to the Ras Mohammed park.',
  ],
  'edfu': [
    'Edfu',
    'Egypt',
    'edfu.jpg',
    'A town between Luxor and Aswan with one of the best kept temples of '
        'Egypt.',
  ],
  'dendera': [
    'Dendera',
    'Egypt',
    'dendera.jpg',
    'A temple of Hathor north of Luxor, known for its painted ceiling.',
  ],
};

Future<void> _handle(HttpRequest request) async {
  final path = request.uri.path;
  final method = request.method;
  final lower = path.toLowerCase();
  final signedIn =
      request.headers.value(HttpHeaders.authorizationHeader) != null;
  final base = 'http://${request.headers.host}:${request.headers.port ?? 80}';

  if (lower.startsWith('/images/')) return _image(request);

  final raw =
      await request.fold<List<int>>([], (all, part) => all..addAll(part));
  Map<String, dynamic> body = {};
  if (request.headers.contentType?.mimeType == 'application/json' &&
      raw.isNotEmpty) {
    final decoded = jsonDecode(utf8.decode(raw));
    if (decoded is Map<String, dynamic>) body = decoded;
  }

  if (path == '/_mock') {
    _failing = (body['fail'] as String?) ?? _failing;
    _failStatus = (body['status'] as int?) ?? 500;
    _delay = (body['delay'] as int?) ?? _delay;
    _numbers = (body['numbers'] as bool?) ?? _numbers;
    _config = (body['config'] as Map<String, dynamic>?) ?? _config;
    if (body['reset'] == true) _reset();
    return _json(request, {'fail': _failing, 'delay': _delay});
  }

  stdout.writeln('$method ${request.uri}'
      '${body.isEmpty ? '' : ' ${_short(jsonEncode(body))}'}');
  final slow = lower.contains('gemini/ask') ||
      lower.contains('regenerate') ||
      lower.contains('generate_specific') ||
      lower.contains('/api/chat');
  await Future<void>.delayed(Duration(milliseconds: slow ? _aiDelay : _delay));

  if (_failing.isNotEmpty && path.contains(_failing)) {
    return _json(request, {'success': false}, status: _failStatus);
  }

  Future<void> ok(Map<String, dynamic> data) =>
      _json(request, {'success': true, ...data});

  final id = path.split('/').last;
  switch (lower) {
    case '/app-config.json':
      return _json(request, _config);
    case '/api/auth/login':
      if ((body['password'] as String? ?? '').isEmpty ||
          body['password'] == 'wrong') {
        return _json(request, {'message': 'Invalid email or password'},
            status: 401);
      }
      return ok({'token': 'mock-token', 'username': 'Mona Adel'});
    case '/api/auth/register':
      return ok({'message': 'Account created.'});
    case '/api/auth/forgot-password':
      return ok({'message': 'A code was sent to your e-mail.'});
    case '/api/auth/verify-otp':
      return request.uri.queryParameters['otp'] == '123456'
          ? ok({'message': 'Code accepted.'})
          : _json(request, {'message': 'Wrong code'}, status: 400);
    case '/api/auth/reset-password':
      return ok({'message': 'Password changed.'});
    case '/api/home/gethome':
      // The real API returns the places in a new order for every request.
      final page = int.parse(request.uri.queryParameters['page'] ?? '1');
      final size = int.parse(request.uri.queryParameters['pagesize'] ?? '8');
      final ids = _places.keys.toList()..shuffle(Random());
      final part = ids.skip((page - 1) * size).take(size);
      return ok({
        'page': page,
        'pageSize': size,
        'youMightAlsoLike': [
          for (final id in part) _card(base, id, signedIn: signedIn),
        ],
      });
    case '/api/trip-options':
      return _json(request, {}, status: 404);
    case '/api/places/nearby':
      return ok(_nearby(request, base));
    case '/api/photoapi/upload':
      return ok({
        'labels': ['Temple', 'Ruins', 'Column'],
        'places': [
          for (final id in ['luxor', 'edfu', 'dendera'])
            {
              'name': _places[id]![0],
              'rating': 4.6,
              'photoUrl': '$base/images/${_places[id]![2]}',
              'address': '${_places[id]![0]}, ${_places[id]![1]}',
            },
        ],
      });
    case '/api/chat':
      return _chat(request, body);
  }

  if (lower.startsWith('/api/home/places/')) {
    final place = _places[id];
    if (place == null) return _json(request, {}, status: 404);
    return ok({'place': _details(base, id)});
  }

  if (!signedIn) return _json(request, {}, status: 401);

  switch (lower) {
    case '/api/user/getdetails':
      return ok({'data': _user});
    case '/api/user/edit-profile':
      final name = (body['fullName'] as String? ?? '').split(' ');
      _user
        ..['firstName'] = name.first
        ..['lastName'] = name.skip(1).join(' ')
        ..['phoneNumber'] = body['phoneNumber'] ?? _user['phoneNumber']
        ..['country'] = body['country'] ?? _user['country']
        ..['birthofdate'] = body['Birthofdate'] ?? _user['birthofdate']
        ..['gender'] = body['Gender'] ?? _user['gender'];
      return ok({'message': 'Profile updated.'});
    case '/api/user/change_password':
      return body['OldPassword'] == 'wrong'
          ? _json(request, {'message': 'The current password is wrong'},
              status: 400)
          : ok({'message': 'Password changed.'});
    case '/api/user/deleteprofile':
      _reset();
      return ok({'message': 'Your account is gone.'});
    case '/api/user/edit_photo':
      _user['profileImageUrl'] = '$base/images/siwa.jpg';
      return ok({'message': 'Photo updated.'});
    case '/api/home/favourites':
      return ok({
        'total': _favourites.length,
        'favourites': [
          for (final id in _favourites)
            {
              ..._card(base, id, signedIn: true),
              'rating': _average(id),
              'createdAt': DateTime.now().toIso8601String(),
            },
        ],
      });
    case '/api/gemini/ask_gemini':
      return ok({
        'tripData': _absolute(
            base,
            _plan(body['country'] as String,
                (body['NumberOfDays'] as num).toInt())),
        'geminiRequest': body,
      });
    case '/api/gemini/regenerate_trip':
      final asked = body['geminiRequest'] as Map<String, dynamic>;
      final old = body['tripData'] as Map<String, dynamic>;
      final plan = _plan(
        '${asked['country']}',
        (asked['numberOfDays'] as num).toInt(),
        variant: 1,
      )..['tripId'] = old['tripId'];
      return ok({'tripData': _absolute(base, plan), 'geminiRequest': asked});
    case '/api/gemini/save_trip':
      final asked = body['geminiRequest'] as Map<String, dynamic>? ?? {};
      final tripId = 'trip-${_nextId++}';
      _trips.insert(
        0,
        _storedTrip(
          tripId,
          body['tripData'] as Map<String, dynamic>,
          '${asked['season'] ?? 'summer'}',
          '${asked['budget'] ?? ''}',
          [for (final i in asked['interestTypes'] as List? ?? []) '$i'],
          0,
        ),
      );
      return ok({'message': 'Trip saved successfully.', 'tripId': tripId});
    case '/api/gemini/my_trips':
      return ok({
        'totalTrips': _trips.length,
        'trips': [
          for (final trip in _trips)
            _absolute(base, Map.of(trip)..remove('days')),
        ],
      });
    case '/api/gemini/generate_specific_plan':
      return ok({
        'tripData': _absolute(
            base,
            _plan(body['region'] as String,
                (body['numberOfDays'] as num).toInt()))
          ..['tripId'] = 'trip-${_nextId++}',
      });
    case '/api/activityroute/get-route':
      return ok(_route(body['waypoints'] as List));
  }

  if (lower.startsWith('/api/gemini/my_trips/')) {
    final trip = _trips.where((t) => t['tripId'] == id).firstOrNull;
    return trip == null
        ? _json(request, {}, status: 404)
        : ok({'trip': _absolute(base, trip)});
  }
  if (lower.startsWith('/api/home/favourites/')) {
    method == 'DELETE' ? _favourites.remove(id) : _favourites.add(id);
    return ok({});
  }
  if (lower.startsWith('/api/home/reviews/')) {
    if (method == 'POST') {
      (_reviews[id] ??= []).insert(
        0,
        _review('r${_nextId++}', '${_user['firstName']} ${_user['lastName']}',
            'u1', (body['rating'] as num).toInt(), '${body['comment']}', 0),
      );
      return ok({});
    }
    for (final list in _reviews.values) {
      final index = list.indexWhere((r) => r['id'] == id);
      if (index < 0) continue;
      if (method == 'DELETE') {
        list.removeAt(index);
      } else {
        list[index] = {
          ...list[index],
          'comment': body['comment'],
          'rating': body['rating'],
        };
      }
      return ok({});
    }
  }
  return _json(request, {}, status: 404);
}

double _average(String id) {
  final reviews = _reviews[id] ?? const [];
  if (reviews.isEmpty) return 0;
  final sum = reviews.fold<num>(0, (sum, r) => sum + (r['rating'] as num));
  return sum / reviews.length;
}

Map<String, dynamic> _card(String base, String id, {required bool signedIn}) {
  final place = _places[id]!;
  return {
    'id': id,
    'name': place[0],
    'country': place[1],
    'imageUrl': '$base/images/${place[2]}',
    'isFavourite': signedIn && _favourites.contains(id),
  };
}

Map<String, dynamic> _details(String base, String id) {
  final reviews = _reviews[id] ?? const [];
  Map<String, dynamic> item(String name, String image, double rating) => {
        'id': name,
        'name': name,
        'imageUrl': '$base/images/$image',
        'rating': rating,
      };
  return {
    ..._card(base, id, signedIn: false),
    'description': _places[id]![3],
    'hotels': id == 'luxor'
        ? [
            item('Nile view hotel', 'aswan.jpg', 4.4),
            item('West bank guest house', 'siwa.jpg', 4.7),
          ]
        : <Object>[],
    'restaurants': id == 'luxor'
        ? [item('Corniche restaurant', 'sharm.jpg', 4.2)]
        : <Object>[],
    'activities': id == 'luxor'
        ? [
            item('Balloon ride', 'aswan.jpg', 4.8),
            item('Karnak temple', 'dendera.jpg', 4.9),
          ]
        : <Object>[],
    'reviews': reviews,
    'ratingSummary': {
      'average': _average(id),
      'totalReviews': reviews.length,
      'distribution': [
        for (var star = 5; star >= 1; star--)
          {
            'star': star,
            'percentage': reviews.isEmpty
                ? 0
                : reviews.where((r) => r['rating'] == star).length *
                    100 /
                    reviews.length,
          },
      ],
    },
  };
}

Map<String, dynamic> _nearby(HttpRequest request, String base) {
  final lat = double.parse(request.uri.queryParameters['lat']!);
  final lng = double.parse(request.uri.queryParameters['lng']!);
  Map<String, dynamic> place(String name, String category, double dLat,
          double dLng, int meters, String image, double rating, bool open) =>
      {
        'id': name,
        'name': name,
        'primaryCategory': category,
        'categories': [category],
        'vicinity': 'Corniche Street',
        'location': {'lat': lat + dLat, 'lng': lng + dLng},
        'distanceMeters': meters,
        'distanceText': meters < 1000 ? '$meters m' : '${meters / 1000} km',
        'rating': rating,
        'openNow': open,
        'photoUrl': '$base/images/$image',
      };
  final results = [
    place('Riverside Café', 'Cafe', .002, .001, 240, 'sharm.jpg', 4.5, true),
    place('Old Market', 'Shopping', -.004, .003, 610, 'dendera.jpg', 4.2, true),
    place('City Food Store', 'Supermarket', .008, -.004, 980, 'edfu.jpg', 4.7,
        false),
    place('Palm Garden', 'Restaurant', .012, .009, 1700, 'siwa.jpg', 4.1, true),
    place('Fish & Nile', 'Restaurant', -.006, -.008, 1100, 'dahab.jpg', 4.4,
        true),
  ];
  final sections = <String, List<Map<String, dynamic>>>{};
  for (final result in results) {
    (sections['${result['primaryCategory']}'] ??= []).add(result);
  }
  return {
    'center': {'lat': lat, 'lng': lng},
    'count': results.length,
    'results': results,
    'sections': sections,
    'availableCategories': ['All', ...sections.keys],
  };
}

const _stops = [
  [
    'Karnak Temple',
    'lat: 25.7188, lng: 32.6573',
    'dendera.jpg',
    'Walk through the hall of 134 columns and along the sacred lake.',
    '450 EGP'
  ],
  [
    'Luxor Temple',
    'lat: 25.6995, lng: 32.6391',
    'edfu.jpg',
    'See the avenue of sphinxes when the lights come on.',
    '400 EGP'
  ],
  [
    'Valley of the Kings',
    'lat: 25.7402, lng: 32.6014',
    'luxor.jpg',
    'Three royal tombs are part of the ticket. Bring water.',
    '600 EGP'
  ],
  [
    'Hatshepsut Temple',
    'lat: 25.7380, lng: 32.6066',
    'siwa.jpg',
    'Three terraces against the cliffs of Deir el-Bahari.',
    '360 EGP'
  ],
  [
    'Nile felucca',
    'lat: 25.6980, lng: 32.6355',
    'aswan.jpg',
    'An hour on the river at sunset.',
    '300 EGP'
  ],
  [
    'Luxor Museum',
    'lat: 25.7077, lng: 32.6447',
    'sharm.jpg',
    'A small collection with very good lighting and signs.',
    '300 EGP'
  ],
];

/// The picture of a sample place with this name or country, or any of them.
String _pictureOf(String destination) {
  final name = destination.toLowerCase();
  final places = _places.values;
  final match = places
      .where((place) =>
          place[0].toLowerCase() == name || place[1].toLowerCase() == name)
      .firstOrNull;
  return (match ?? places.elementAt(name.length % places.length))[2];
}

Map<String, dynamic> _plan(String destination, int days, {int variant = 0}) {
  const times = ['Morning', 'Afternoon', 'Evening'];
  return {
    'destination': destination,
    'countryImage': '/images/${_pictureOf(destination)}',
    'days': [
      for (var day = 0; day < days; day++)
        {
          'day': day + 1,
          'title': [
            'Temples of the east bank',
            'Across the river',
            'A slow day by the Nile',
          ][(day + variant) % 3],
          'estimatedDayCost': _numbers ? 1150 : '1150 EGP',
          'activities': [
            for (var i = 0; i < 3; i++)
              () {
                final stop = _stops[(day * 2 + i + variant) % _stops.length];
                return {
                  'time': times[i],
                  'place': stop[0],
                  'coordinates': stop[1],
                  'image': '/images/${stop[2]}',
                  'description': stop[3],
                  'estimatedCost': stop[4],
                  'transportation': [
                    {
                      'from': i == 0
                          ? 'Hotel'
                          : _stops[(day * 2 + i - 1 + variant) % _stops.length]
                              [0],
                      'to': stop[0],
                      'method': i.isEven ? 'Taxi' : 'Walk',
                      'estimatedCost': i.isEven ? '80 EGP' : '0',
                    },
                  ],
                };
              }(),
          ],
        },
    ],
    'totalEstimatedCost': '${1200 * days} EGP',
    'budgetTips': 'Buy a combined ticket for the west bank and share taxis.',
    'travelTips': 'Start early, carry water and keep small notes for tips.',
    'emergencycontact': 'Police: 122, Ambulance: 123, Tourist police: 126',
    'tripId': '00000000-0000-0000-0000-000000000000',
  };
}

Map<String, dynamic> _storedTrip(String id, Map<String, dynamic> plan,
        String season, String budget, List<String> interests, int daysAgo) =>
    {
      ...plan,
      'tripId': id,
      'country': plan['destination'],
      'numberOfDays': (plan['days'] as List).length,
      'budgetRange': budget,
      'season': season,
      'interests': interests,
      'createdAt':
          DateTime.now().subtract(Duration(days: daysAgo)).toIso8601String(),
    };

Map<String, dynamic> _route(List<dynamic> waypoints) {
  final points = [
    for (final point in waypoints)
      [(point['lat'] as num).toDouble(), (point['lng'] as num).toDouble()],
  ];
  // A corner between two stops makes the line look like streets.
  final line = <List<double>>[];
  for (var i = 0; i < points.length; i++) {
    if (i > 0) line.add([points[i - 1][0], points[i][1]]);
    line.add(points[i]);
  }
  Map<String, double> at(List<double> p) => {'lat': p[0], 'lng': p[1]};
  return {
    'canDrawRoute': true,
    'polyline': _encode(line),
    'totalDistance': '${(2.4 * (points.length - 1)).toStringAsFixed(1)} km',
    'totalDuration': '${8 * (points.length - 1)} mins',
    'steps': [
      for (var i = 1; i < line.length; i++)
        {
          'instruction': i.isOdd
              ? 'Turn right onto Corniche Street'
              : 'Turn left and continue to the stop',
          'duration': '4 mins',
          'distance': '1.2 km',
          'startLocation': at(line[i - 1]),
          'endLocation': at(line[i]),
        },
    ],
  };
}

String _encode(List<List<double>> points) {
  final out = StringBuffer();
  var last = [0, 0];
  for (final point in points) {
    final now = [(point[0] * 1e5).round(), (point[1] * 1e5).round()];
    for (var i = 0; i < 2; i++) {
      var value = (now[i] - last[i]) << 1;
      if (value < 0) value = ~value;
      while (value >= 0x20) {
        out.writeCharCode((0x20 | (value & 0x1f)) + 63);
        value >>= 5;
      }
      out.writeCharCode(value + 63);
    }
    last = now;
  }
  return out.toString();
}

Future<void> _chat(HttpRequest request, Map<String, dynamic> body) {
  final prompt = '${(body['payload'] as Map?)?['prompt'] ?? ''}';
  final arabic = RegExp('[\u0600-\u06FF]').hasMatch(prompt);
  switch (body['action']) {
    case 'create-context':
      return _json(request, {
        'success': true,
        'result': {'contextId': 'context-${_nextId++}'},
      });
    case 'chat':
      return _json(request, {
        'success': true,
        'result': {
          'response': arabic
              ? 'أنصحك بيومين في الأقصر:\n\n**اليوم الأول**\n* معبد الكرنك '
                  'صباحًا\n* معبد الأقصر بعد الغروب\n\n**اليوم الثاني**\n'
                  '* وادي الملوك\n* رحلة فلوكة في النيل'
              : 'Two days work well in Luxor:\n\n**Day one**\n* Karnak in the '
                  'morning\n* Luxor Temple after sunset\n\n**Day two**\n'
                  '* Valley of the Kings\n* A felucca on the Nile',
        },
      });
    default:
      return _json(request, {'success': true, 'result': <String, dynamic>{}});
  }
}

/// Turns `/images/...` into addresses on this server.
Map<String, dynamic> _absolute(String base, Map<String, dynamic> data) =>
    jsonDecode(
      jsonEncode(data).replaceAll('"/images/', '"$base/images/'),
    ) as Map<String, dynamic>;

Future<void> _image(HttpRequest request) async {
  final name = Uri.decodeComponent(request.uri.pathSegments.last);
  final file = File('tool/pictures/$name');
  if (name.contains('..') || !file.existsSync()) {
    request.response.statusCode = 404;
    return request.response.close();
  }
  request.response.headers.contentType = ContentType('image', 'jpeg');
  await request.response.addStream(file.openRead());
  return request.response.close();
}

Future<void> _json(HttpRequest request, Object data, {int status = 200}) {
  request.response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(data));
  return request.response.close();
}

String _short(String text) =>
    text.length > 160 ? '${text.substring(0, 160)}…' : text;
