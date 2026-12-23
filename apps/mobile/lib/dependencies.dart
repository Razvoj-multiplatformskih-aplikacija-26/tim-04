import 'package:api_client/api_client.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_sessions.dart';
import 'data/fake_shelter_repository.dart';
import 'data/local/local_database.dart';
import 'data/local_first_requests.dart';
import 'data/local_first_sessions.dart';
import 'data/plugin_device_alerts.dart';
import 'data/seed.dart';

final class AppDependencies {
  AppDependencies({
    required this.animals,
    required this.requests,
    required this.requestsFeed,
    required SessionRepository sessions,
    this.queuesChanges = false,
    this.unsentWithdrawals = const Stream.empty(),
    this.fakeRepository,
    this.alerts = const NoDeviceAlerts(),
  }) : logIn = LogIn(sessions: sessions),
       restoreSession = RestoreSession(sessions: sessions),
       logOut = LogOut(sessions: sessions),
       sessionExpirations = sessions.expirations;

  factory AppDependencies.server({required Uri baseUri, required TokenStore tokens}) {
    final api = ApiClient(baseUri: baseUri, tokens: tokens);
    final database = LocalDatabase(
      driftDatabase(
        name: 'utociste',
        native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
      ),
    );
    final animals = HttpAnimalRepository(api);
    final server = HttpAdoptionRequestRepository(api);
    final alerts = PluginDeviceAlerts();
    final requests = LocalFirstRequests(
      requests: server,
      animals: animals,
      sender: server,
      database: database,
      clock: const SystemClock(),
      announceRejection: AnnounceRejection(alerts: alerts),
    );
    return AppDependencies(
      animals: animals,
      requests: requests,
      requestsFeed: requests,
      queuesChanges: true,
      alerts: alerts,
      unsentWithdrawals: requests.watchUnsent(),
      sessions: LocalFirstSessions(remote: HttpSessionRepository(api), database: database),
    );
  }

  factory AppDependencies.fake({FakeShelterRepository? repository, SessionRepository? sessions, DeviceAlerts? alerts}) {
    final fake = repository ?? FakeShelterRepository();
    final requests = FakeAdoptionRequestRepository(fake);
    return AppDependencies(
      animals: fake,
      requests: requests,
      requestsFeed: OnlineRequestsFeed(requests: requests, animals: fake, clock: const SystemClock()),
      sessions: sessions ?? FakeSessions(signedIn: currentUser),
      fakeRepository: fake,
      alerts: alerts ?? const NoDeviceAlerts(),
    );
  }

  final AnimalRepository animals;
  final AdoptionRequestRepository requests;
  final RequestsFeed requestsFeed;
  final bool queuesChanges;
  final Stream<int> unsentWithdrawals;
  final FakeShelterRepository? fakeRepository;
  final DeviceAlerts alerts;
  final LogIn logIn;
  final RestoreSession restoreSession;
  final LogOut logOut;
  final Stream<void> sessionExpirations;
}
