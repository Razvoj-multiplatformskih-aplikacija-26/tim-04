import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

class RejectedChanges extends StatelessWidget {
  const RejectedChanges({super.key, this.only});

  final AdoptionRequestId? only;

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<AdoptionRequestBloc>();
    final (rejections, animals) = switch (bloc.state) {
      RequestsLoaded(:final rejections, :final animals) => (
        [
          for (final change in rejections)
            if (only == null || change.requestId == only) change,
        ],
        animals,
      ),
      _ => (const <RejectedChange>[], const <AnimalId, Animal>{}),
    };
    if (rejections.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: scheme.errorContainer,
        child: Column(
          children: [
            for (final change in rejections)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: scheme.onErrorContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rejectionMessage(change, animalName: animals[change.animalId]?.name.text),
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
                      ),
                    ),
                    TextButton(
                      onPressed: () => bloc.add(RequestRejectionAcknowledged(change.key)),
                      child: const Text('U redu'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String rejectionMessage(RejectedChange change, {String? animalName}) {
  final which = animalName == null ? 'Zahtev za udomljavanje' : 'Zahtev za udomljavanje ($animalName)';
  return switch ((change.current, change.reason)) {
    (AdoptionRequestStatus.approved, _) =>
      '$which je u međuvremenu odobren, pa povlačenje nije prihvaćeno. '
          'Ako ne želite udomljavanje, javite se utočištu.',
    (AdoptionRequestStatus.rejected, _) => '$which je u međuvremenu odbijen, pa povlačenje nije potrebno.',
    (_, final reason?) => '$which nije povučen. ${reason.message}',
    (_, null) => '$which nije povučen. Razlog nije poznat ovoj verziji aplikacije.',
  };
}
