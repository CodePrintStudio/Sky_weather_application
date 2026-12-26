import 'package:flutter/widgets.dart';

import '../data/weather_repository.dart';
import '../models/weather_condition.dart';
import '../models/weather_models.dart';

enum LoadStatus { loading, ready, error }

/// App state: selected place, preview scene, saved places and search.
class WeatherController extends ChangeNotifier {
  WeatherController(this._repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final WeatherRepository _repository;
  final DateTime Function() _clock;

  LoadStatus _status = LoadStatus.loading;
  WeatherSnapshot? _snapshot;
  Object? _error;
  Place _place = const Place(
    city: 'Kuala Lumpur',
    country: 'Malaysia',
    condition: WeatherCondition.sunny,
    temperature: 29,
    utcOffsetMinutes: 480,
  );
  WeatherCondition _scene = WeatherCondition.sunny;
  List<Place> _catalog = const [];
  List<Place> _saved = const [];
  String _query = '';
  int _requestId = 0;

  LoadStatus get status => _status;
  WeatherSnapshot? get snapshot => _snapshot;
  Object? get error => _error;
  Place get place => _place;
  WeatherCondition get scene => _scene;
  List<Place> get savedPlaces => List.unmodifiable(_saved);
  String get query => _query;

  /// Cities matching the search text, or empty when there is no query.
  List<Place> get searchResults {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return [
      for (final p in _catalog)
        if (p.city.toLowerCase().contains(q) ||
            p.country.toLowerCase().contains(q))
          p,
    ];
  }

  /// Current time in the selected place, derived from the device clock.
  String get localTime {
    final t = _clock().toUtc().add(Duration(minutes: _place.utcOffsetMinutes));
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  bool isSaved(Place p) => _saved.contains(p);

  Future<void> initialize() async {
    try {
      final results = await Future.wait([
        _repository.catalog(),
        _repository.defaultSavedPlaces(),
      ]);
      _catalog = results[0];
      _saved = results[1];
    } catch (e) {
      _fail(e);
      return;
    }
    await refresh();
  }

  /// Loads data for the current place and scene. Also used for Retry.
  Future<void> refresh() async {
    final id = ++_requestId;
    if (_snapshot == null) {
      _status = LoadStatus.loading;
      notifyListeners();
    }
    try {
      final s = await _repository.load(_place, scene: _scene);
      if (id != _requestId) return;
      _snapshot = s;
      _status = LoadStatus.ready;
      _error = null;
      notifyListeners();
    } catch (e) {
      if (id != _requestId) return;
      _fail(e);
    }
  }

  void _fail(Object e) {
    _error = e;
    _status = LoadStatus.error;
    notifyListeners();
  }

  /// Switches the demo preview condition.
  Future<void> setScene(WeatherCondition scene) {
    if (scene.scene == _scene && _snapshot != null) return Future.value();
    _scene = scene.scene;
    return refresh();
  }

  /// Makes [p] the current city and shows its sample condition.
  Future<void> selectPlace(Place p) {
    _place = p;
    _scene = p.condition.scene;
    _query = '';
    return refresh();
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void toggleSaved(Place p) {
    _saved = isSaved(p) ? _saved.where((s) => s != p).toList() : [..._saved, p];
    notifyListeners();
  }
}

/// Exposes the [WeatherController] to the widget tree.
class WeatherScope extends InheritedNotifier<WeatherController> {
  const WeatherScope({
    super.key,
    required WeatherController controller,
    required super.child,
  }) : super(notifier: controller);

  static WeatherController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WeatherScope>();
    assert(scope != null, 'WeatherScope missing above this context');
    return scope!.notifier!;
  }
}
