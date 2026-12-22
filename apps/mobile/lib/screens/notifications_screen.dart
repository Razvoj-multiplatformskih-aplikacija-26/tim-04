import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import '../dependencies.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final _askForAlerts = AskForAlerts(alerts: context.read<AppDependencies>().alerts);
  AlertOutcome? _outcome;

  @override
  void initState() {
    super.initState();
    _ask();
  }

  Future<void> _ask() async {
    final outcome = await _askForAlerts();
    if (mounted) setState(() => _outcome = outcome);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Obaveštenja')),
    body: switch (_outcome) {
      null => const LoadingView(),
      final outcome => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(notificationsIcon(outcome), size: 48),
            const SizedBox(height: 16),
            Text(notificationsText(outcome), style: Theme.of(context).textTheme.bodyLarge),
            if (outcome == AlertOutcome.permissionDenied) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(onPressed: _ask, child: const Text('Pokušaj ponovo')),
            ],
          ],
        ),
      ),
    },
  );
}

String notificationsText(AlertOutcome outcome) => switch (outcome) {
  AlertOutcome.shown => 'Obaveštenja su uključena.',
  AlertOutcome.permissionDenied => 'Obaveštenja su isključena. Uključite ih u podešavanjima telefona.',
  AlertOutcome.notAvailable =>
    'Obaveštenja nisu dostupna na ovom uređaju. Odbijene izmene vidite na ekranu Moji zahtevi.',
};

IconData notificationsIcon(AlertOutcome outcome) => switch (outcome) {
  AlertOutcome.shown => Icons.notifications_active_outlined,
  AlertOutcome.permissionDenied => Icons.notifications_off_outlined,
  AlertOutcome.notAvailable => Icons.notifications_none_outlined,
};
