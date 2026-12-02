/// UiState lengkap: memuat, data, kosong, galat.
sealed class UiState<T> {
  const UiState();
}

class UiLoading<T> extends UiState<T> {
  const UiLoading();
}

class UiData<T> extends UiState<T> {
  const UiData(this.data, {this.fromCache = false});
  final T data;
  final bool fromCache; // true = data dari cache (offline)
}

class UiEmpty<T> extends UiState<T> {
  const UiEmpty();
}

class UiError<T> extends UiState<T> {
  const UiError(this.message);
  final String message;
}
