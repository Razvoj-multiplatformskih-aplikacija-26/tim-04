import 'package:flutter/material.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

class CatalogFailureView extends StatelessWidget {
  const CatalogFailureView({super.key, required this.cause, required this.onRetry});

  static const offlineMessage = 'Katalog traži vezu sa serverom. Vaši zahtevi su dostupni i bez mreže.';

  final Object cause;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => FailureView(
    cause: cause,
    message: switch (cause) {
      RepositoryException(failure: RepositoryFailure.unreachable) => offlineMessage,
      _ => null,
    },
    onRetry: onRetry,
  );
}
