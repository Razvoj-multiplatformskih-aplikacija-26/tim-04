import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

class RequestsConnectionLamp extends StatelessWidget {
  const RequestsConnectionLamp({super.key});

  @override
  Widget build(BuildContext context) {
    final (refreshedAt, failure) = switch (context.watch<AdoptionRequestBloc>().state) {
      RequestsLoaded(:final refreshedAt, :final refreshFailure) => (refreshedAt, refreshFailure),
      RequestsFailure(:final cause) => (null, cause),
      RequestsLoading() => (null, null),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConnectionLamp(refreshedAt: refreshedAt, failure: failure, now: DateTime.now()),
      ),
    );
  }
}
