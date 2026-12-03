import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/ui_state.dart';
import 'weather.dart';
import 'weather_repository.dart';

class WeatherViewModel extends ChangeNotifier {
  WeatherViewModel(this._repository);
  final WeatherRepository _repository;

  UiState<Weather> state = const UiLoading();
  bool _disposed = false;

  Future<void> load() async {
    state = const UiLoading();
    notifyListeners();
    try {
      state = UiSuccess(await _repository.today());
    } on Failure catch (f) {
      state = UiError(f.message);
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
