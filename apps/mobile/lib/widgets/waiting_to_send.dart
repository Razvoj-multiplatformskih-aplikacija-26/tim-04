import 'package:flutter/material.dart';

class WaitingToSend extends StatelessWidget {
  const WaitingToSend({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule, size: 16, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text('Čeka slanje', style: theme.textTheme.labelMedium?.copyWith(color: color)),
        ),
      ],
    );
  }
}
