import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:use_cases/use_cases.dart';

Future<void> logOut(BuildContext context) async {
  final session = context.read<SessionBloc>();
  final user = context.read<User>();
  final (failure, waiting) = switch (context.read<AdoptionRequestBloc>().state) {
    RequestsLoaded(:final refreshFailure, :final pending) => (refreshFailure, pending.length),
    RequestsFailure(:final cause) => (cause, 0),
    RequestsLoading() => (null, 0),
  };
  final offline = failure is RepositoryException && failure.failure == RepositoryFailure.unreachable;
  if (offline || waiting > 0) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(offline ? 'Odjaviti se bez veze sa serverom?' : 'Odjaviti se pre slanja povlačenja?'),
        content: Text(
          [
            if (offline)
              'Prijava traži vezu sa serverom; dok se veza ne vrati, na ovom telefonu niko ne može da se prijavi.',
            'Odjava briše zahteve sačuvane na ovom telefonu.',
            if (waiting > 0)
              'Neposlata povlačenja: $waiting. Ostaju na telefonu i šalju se kada se ponovo prijavite '
                  'kao ${user.name}.',
          ].join(' '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Ostani prijavljen')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Odjavi se')),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  session.add(const SessionLogOutRequested());
}
