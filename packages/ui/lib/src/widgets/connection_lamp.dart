import 'package:flutter/material.dart';
import 'package:use_cases/use_cases.dart';

import '../text/failures.dart';
import '../text/serbian.dart';

class ConnectionLamp extends StatelessWidget {
  const ConnectionLamp({super.key, required this.refreshedAt, required this.failure, required this.now});

  final DateTime? refreshedAt;
  final Object? failure;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lastContact = switch (refreshedAt) {
      null => null,
      final at when DateUtils.isSameDay(at.toLocal(), now.toLocal()) => 'poslednja veza ${formatTime(at)}',
      final at => 'poslednja veza ${formatDateAndTime(at)}',
    };
    final (background, foreground, label) = switch (failure) {
      null when refreshedAt == null => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant, 'Povezivanje…'),
      null => (scheme.primaryContainer, scheme.onPrimaryContainer, 'Na mreži'),
      RepositoryException(failure: RepositoryFailure.unreachable) => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        ['Van mreže', ?lastContact].join(' · '),
      ),
      RepositoryException(failure: RepositoryFailure.serverError) => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        ['Greška na serveru', ?lastContact].join(' · '),
      ),
      _ => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        ['Osvežavanje nije uspelo', ?lastContact].join(' · '),
      ),
    };
    final details = [
      if (failure case final failure?) failureMessage(failure, fallback: 'Osvežavanje nije uspelo.') else '$label.',
      if (refreshedAt case final at?) 'Poslednje osveženje: ${formatDateAndTime(at)}.',
    ].join(' ');
    return Semantics(
      container: true,
      liveRegion: true,
      label: details,
      child: ExcludeSemantics(
        child: Tooltip(
          message: details,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
