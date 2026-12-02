import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../models/lomba.dart';
import '../models/ui_state.dart';
import '../repository/lomba_repository.dart';

class LombaListState extends ChangeNotifier {
  LombaListState(this._repo);
  final LombaRepository _repo;

  UiState<List<Lomba>> state = const UiLoading();

  Future<void> load({bool refresh = false}) async {
    if (!refresh || state is! UiData) {
      state = const UiLoading();
      notifyListeners();
    }
    try {
      final r = await _repo.list();
      state = r.items.isEmpty
          ? const UiEmpty()
          : UiData(r.items, fromCache: r.fromCache);
    } on ApiException catch (e) {
      if (state is! UiData) state = UiError(e.message);
    }
    notifyListeners();
  }
}
