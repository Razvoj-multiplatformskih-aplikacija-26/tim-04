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

const _name = 'utociste_test_conflict';

late Pool<void> database;
late Pool<void> serverDatabase;
late RelicServer server;
late Uri base;
late Map<String, String> tokens;

Map<String, String> as(String userId) => {
  'Content-Type': 'application/json',
  'Authorization': 'Bearer ${tokens[userId]}',
};

Uri at(String path) => base.replace(path: path);

String seededRequest(int number) => '00000000-0000-4000-8000-${number.toString().padLeft(12, '0')}';

String codeOf(http.Response response) => (jsonDecode(response.body) as Map<String, Object?>)['code']! as String;

Future<http.Response> approve(String userId, String requestId) =>
    http.post(at(ApiPaths.approval(requestId)), headers: as(userId));

Future<http.Response> withdraw(String userId, String requestId, {String? key}) => http.post(
  at(ApiPaths.withdrawal(requestId)),
  headers: {...as(userId), ApiHeaders.idempotencyKey: ?key},
);

Future<String> statusOf(String requestId) async {
  final rows = await database.execute(
    Sql.named('SELECT status FROM adoption_requests WHERE id = @id::uuid'),
    parameters: {'id': requestId},
  );
  return rows.single.single! as String;
}

Future<(String, String?)> animalState(String animalId) async {
  final rows = await database.execute(
    Sql.named('SELECT status, reserved_request FROM animals WHERE id = @animal'),
    parameters: {'animal': animalId},
  );
  final [status, reservedRequest] = rows.single;
  return (status! as String, reservedRequest as String?);
}

Uri _manyConnections() {
  final url = Uri.parse(serverEnvironment()['DATABASE_URL']!);
  return url.replace(path: '/$_name', queryParameters: {...url.queryParameters, 'max_connection_count': '8'});
}

void main() {
  setUp(() async {
    database = await freshTestDatabase(_name);
    await seedDemoData(database, demoPassword: 'test-password');
    serverDatabase = Pool<void>.withUrl(_manyConnections().toString());
    const clock = SystemClock();
    final animals = PostgresAnimalRepository(serverDatabase);
    final sessions = SessionHandlers(
      accounts: AccountStore(serverDatabase),
      secret: testSecret,
      ttl: const Duration(hours: 1),
    );
    tokens = await tokensFor(database, sessions);
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      buildHandler(
        animals: AnimalHandlers(animals: animals, clock: clock, newId: newUuid),
        requests: RequestHandlers(
          requests: PostgresAdoptionRequestRepository(serverDatabase),
          animals: animals,
          clock: clock,
          newId: newUuid,
          notifier: const NoopNotifier(),
        ),
        sessions: sessions,
        idempotency: IdempotencyKeys(serverDatabase, clock: clock),
        corsOrigins: const [],
      ),
    );
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDown(() async {
    await server.close();
    await serverDatabase.close();
    await database.close();
  });

  test('a request approved first cannot be withdrawn afterwards and stays approved', () async {
    final approval = await approve('u-coordinator', seededRequest(4));
    expect(approval.statusCode, 200);

    final withdrawal = await withdraw('u-ana', seededRequest(4), key: 'phone-1');

    expect(withdrawal.statusCode, 409);
    expect(codeOf(withdrawal), ErrorCodes.withdrawNotAllowed);
    expect(await statusOf(seededRequest(4)), 'approved');
    expect(await animalState('a-02'), ('reserved', seededRequest(4)));
  });

  test('approving another request for the same animal first makes the withdrawal of this one fail', () async {
    final approval = await approve('u-coordinator', seededRequest(2));
    expect(approval.statusCode, 200);

    final withdrawal = await withdraw('u-marko', seededRequest(1), key: 'phone-1');

    expect(withdrawal.statusCode, 409);
    expect(codeOf(withdrawal), ErrorCodes.withdrawNotAllowed);
    expect(await statusOf(seededRequest(1)), 'rejected');
    expect(await statusOf(seededRequest(2)), 'approved');
  });

  test('the same withdrawal from two devices with different keys succeeds on both as the same intent', () async {
    final first = await withdraw('u-marko', seededRequest(1), key: 'phone-1');
    final second = await withdraw('u-marko', seededRequest(1), key: 'phone-2');

    expect(first.statusCode, 200);
    expect(second.statusCode, 200);
    expect(second.headers[ApiHeaders.idempotentReplayed.toLowerCase()], isNull);
    expect(await statusOf(seededRequest(1)), 'withdrawn');
  });

  test('a withdrawal and an approval of the same request at once: exactly one wins, never both', () async {
    final [withdrawal, approval] = await Future.wait([
      withdraw('u-ana', seededRequest(4), key: 'phone-1'),
      approve('u-coordinator', seededRequest(4)),
    ]);

    final codes = [withdrawal.statusCode, approval.statusCode];
    expect(codes.where((code) => code == 200), hasLength(1));
    expect(codes.where((code) => code == 409), hasLength(1));
    final status = await statusOf(seededRequest(4));
    if (withdrawal.statusCode == 200) {
      expect(status, 'withdrawn');
      expect((await animalState('a-02')).$2, isNull);
    } else {
      expect(status, 'approved');
      expect(codeOf(withdrawal), ErrorCodes.withdrawNotAllowed);
      expect(await animalState('a-02'), ('reserved', seededRequest(4)));
    }
  });
}