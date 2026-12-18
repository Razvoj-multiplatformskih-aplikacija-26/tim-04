import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'support/test_database.dart';

late Pool<void> database;
late RelicServer server;
late Uri base;
late Map<String, String> tokens;

Map<String, String> as(String userId) => {
  'Content-Type': 'application/json',
  'Authorization': 'Bearer ${tokens[userId]}',
};

Map<String, String> withKey(String userId, String key) => {...as(userId), ApiHeaders.idempotencyKey: key};

Uri withdrawal(String id) => base.replace(path: ApiPaths.withdrawal(id));

String seededRequest(int number) => '00000000-0000-4000-8000-${number.toString().padLeft(12, '0')}';

String codeOf(http.Response response) => (jsonDecode(response.body) as Map<String, Object?>)['code']! as String;

Future<String> statusOf(String requestId) async {
  final rows = await database.execute(
    Sql.named('SELECT status FROM adoption_requests WHERE id = @id::uuid'),
    parameters: {'id': requestId},
  );
  return rows.single.single! as String;
}

Future<int> savedKeys(String userId, String key) async {
  final rows = await database.execute(
    Sql.named('SELECT count(*) FROM idempotency_keys WHERE user_id = @user AND key = @key'),
    parameters: {'user': userId, 'key': key},
  );
  return rows.single.single! as int;
}

void main() {
  setUpAll(() async {
    database = await freshTestDatabase('utociste_test_idempotency');
    await seedDemoData(database, demoPassword: 'test-password');
    const clock = SystemClock();
    final animals = PostgresAnimalRepository(database);
    final sessions = SessionHandlers(
      accounts: AccountStore(database),
      secret: testSecret,
      ttl: const Duration(hours: 1),
    );
    tokens = await tokensFor(database, sessions);
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      buildHandler(
        animals: AnimalHandlers(animals: animals, clock: clock, newId: newUuid),
        requests: RequestHandlers(
          requests: PostgresAdoptionRequestRepository(database),
          animals: animals,
          clock: clock,
          newId: newUuid,
          notifier: const NoopNotifier(),
        ),
        sessions: sessions,
        corsOrigins: const [],
        idempotency: IdempotencyKeys(database, clock: clock),
      ),
    );
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  test('a withdrawal repeated with the same key gets the first answer and changes the request once', () async {
    final id = seededRequest(1);

    final first = await http.post(withdrawal(id), headers: withKey('u-marko', 'k-1'));
    final repeated = await http.post(withdrawal(id), headers: withKey('u-marko', 'k-1'));

    expect([first.statusCode, repeated.statusCode], [200, 200]);
    expect(repeated.body, first.body);
    expect(first.headers['idempotent-replayed'], isNull);
    expect(repeated.headers['idempotent-replayed'], 'true');
    expect(await statusOf(id), 'withdrawn');
    expect(await savedKeys('u-marko', 'k-1'), 1);
  });

  test('the same key sent with another request is refused', () async {
    final response = await http.post(withdrawal(seededRequest(2)), headers: withKey('u-marko', 'k-1'));

    expect(response.statusCode, 422);
    expect(codeOf(response), ErrorCodes.idempotencyKeyReused);
    expect(await statusOf(seededRequest(2)), 'pending');
  });

  test('a key belongs to one user, so another user may use the same key', () async {
    final response = await http.post(withdrawal(seededRequest(4)), headers: withKey('u-ana', 'k-1'));

    expect(response.statusCode, 200);
    expect(response.headers['idempotent-replayed'], isNull);
    expect(await statusOf(seededRequest(4)), 'withdrawn');
  });

  test('a request still running with the key waits, and an abandoned one runs again', () async {
    final id = seededRequest(2);
    final headers = withKey('u-jelena', 'k-running');
    final key = {'key': 'k-running'};

    final first = await http.post(withdrawal(id), headers: headers);
    await database.execute(
      Sql.named('UPDATE idempotency_keys SET status = NULL, body = NULL WHERE key = @key'),
      parameters: key,
    );
    final running = await http.post(withdrawal(id), headers: headers);
    await database.execute(
      Sql.named("UPDATE idempotency_keys SET created_at = now() - interval '2 minutes' WHERE key = @key"),
      parameters: key,
    );
    final abandoned = await http.post(withdrawal(id), headers: headers);

    expect([first.statusCode, running.statusCode, abandoned.statusCode], [200, 409, 200]);
    expect(codeOf(running), ErrorCodes.idempotencyKeyInUse);
    expect(await statusOf(id), 'withdrawn');
  });

  test('two withdrawals with the same key at once change the request once', () async {
    final id = seededRequest(3);
    final headers = withKey('u-nikola', 'k-twice');

    final answers = await Future.wait([
      http.post(withdrawal(id), headers: headers),
      http.post(withdrawal(id), headers: headers),
    ]);

    final codes = answers.map((answer) => answer.statusCode).toList();
    expect(codes, everyElement(anyOf(200, 409)));
    expect(codes, contains(200));
    expect(await statusOf(id), 'withdrawn');
    expect(await savedKeys('u-nikola', 'k-twice'), 1);
  });
}
