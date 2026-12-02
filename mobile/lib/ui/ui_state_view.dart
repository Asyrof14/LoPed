import 'package:flutter/material.dart';
import '../models/ui_state.dart';

/// Satu widget untuk keempat keadaan UiState + pull-to-refresh.
class UiStateView<T> extends StatelessWidget {
  const UiStateView({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onData,
    this.emptyText = 'Belum ada data.',
  });

  final UiState<T> state;
  final Future<void> Function() onRefresh;
  final Widget Function(T data) onData;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: switch (state) {
        UiLoading<T>() => _center(const CircularProgressIndicator()),
        UiData<T>(:final data) => onData(data),
        UiEmpty<T>() => _center(Text(emptyText)),
        UiError<T>(:final message) => _center(Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: onRefresh, child: const Text('Coba lagi')),
            ],
          )),
      },
    );
  }

  // Dibungkus ListView agar pull-to-refresh tetap bekerja.
  Widget _center(Widget child) => LayoutBuilder(
        builder: (_, c) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: c.maxHeight,
              child: Center(
                  child: Padding(padding: const EdgeInsets.all(24), child: child)),
            ),
          ],
        ),
      );
}
