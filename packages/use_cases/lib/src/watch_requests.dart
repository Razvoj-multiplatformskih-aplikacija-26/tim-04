import 'package:domain/domain.dart';

import 'ports/requests_feed.dart';

final class WatchRequests {
  const WatchRequests({required this.feed});

  final RequestsFeed feed;

  Stream<RequestsSnapshot?> call(User by) => feed.watch(by);
}

final class RefreshRequests {
  const RefreshRequests({required this.feed});

  final RequestsFeed feed;

  Future<void> call(User by) => feed.refresh(by);
}

final class AcknowledgeRejection {
  const AcknowledgeRejection({required this.feed});

  final RequestsFeed feed;

  Future<void> call(String changeKey) => feed.acknowledge(changeKey);
}
