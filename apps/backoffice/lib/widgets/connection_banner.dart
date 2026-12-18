import 'package:flutter/material.dart';

class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key, required this.reachability, required this.onRetry, required this.child});

  static const message = 'Nema veze sa serverom. Izmene nisu moguće dok se veza ne vrati.';

  final Stream<bool> reachability;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StreamBuilder<bool>(
      stream: reachability,
      initialData: true,
      builder: (context, snapshot) => Column(
        children: [
          if (snapshot.data == false)
            Semantics(
              liveRegion: true,
              container: true,
              child: Material(
                color: scheme.errorContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_off, color: scheme.onErrorContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(message, style: TextStyle(color: scheme.onErrorContainer)),
                        ),
                        TextButton(onPressed: onRetry, child: const Text('Pokušaj ponovo')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
