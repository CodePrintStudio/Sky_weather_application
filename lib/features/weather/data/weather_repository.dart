import '../models/weather_condition.dart';
import '../models/weather_models.dart';

/// Source of weather data. The mock implementation is bundled offline;
/// a live provider can implement this later without touching the UI.
abstract interface class WeatherRepository {
  /// Cities the user can pick from.
  Future<List<Place>> catalog();

  /// Places saved by default.
  Future<List<Place>> defaultSavedPlaces();

  /// Weather for [place] shown with the given preview [scene].
  Future<WeatherSnapshot> load(Place place, {required WeatherCondition scene});
}
