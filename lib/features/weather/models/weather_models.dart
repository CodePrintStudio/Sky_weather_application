import 'weather_condition.dart';

/// Formats a temperature as `29°`.
String temperatureLabel(int value) => '$value°';

/// Formats a day range as `H 32° • L 24°`.
String highLowLabel(int high, int low) => 'H $high° • L $low°';

/// Humidity descriptor shown under the percentage.
String humidityNote(int percent) {
  if (percent <= 40) return 'Dry';
  if (percent <= 75) return 'Comfort';
  return 'Humid';
}

/// Wind descriptor shown under the speed.
String windNote(int kmh) {
  if (kmh < 6) return 'Light air';
  if (kmh < 12) return 'Gentle breeze';
  return 'Moderate breeze';
}

/// UV descriptor shown under the index.
String uvNote(int uv) {
  if (uv <= 0) return 'No risk';
  if (uv < 3) return 'Low';
  if (uv < 6) return 'Moderate';
  return 'Protection';
}

/// Position of a low/high range inside a shared scale, as 0..1 fractions.
({double start, double end}) rangeFractions(
  int low,
  int high, {
  int scaleMin = 22,
  int scaleMax = 35,
}) {
  final span = (scaleMax - scaleMin).toDouble();
  double clamp(num v) => ((v - scaleMin) / span).clamp(0.0, 1.0).toDouble();
  return (start: clamp(low), end: clamp(high));
}

/// A city that can be shown in the app.
class Place {
  const Place({
    required this.city,
    required this.country,
    required this.condition,
    required this.temperature,
    this.utcOffsetMinutes = 0,
  });

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        city: json['city'] as String,
        country: json['country'] as String,
        condition: WeatherCondition.parse(json['condition'] as String?),
        temperature: (json['temperature'] as num).round(),
        utcOffsetMinutes: (json['utcOffsetMinutes'] as num?)?.toInt() ?? 0,
      );

  final String city;
  final String country;
  final WeatherCondition condition;
  final int temperature;
  final int utcOffsetMinutes;

  @override
  bool operator ==(Object other) =>
      other is Place && other.city == city && other.country == country;

  @override
  int get hashCode => Object.hash(city, country);
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) => HourlyForecast(
        time: json['time'] as String,
        temperature: (json['temperature'] as num).round(),
        condition: WeatherCondition.parse(json['condition'] as String?),
      );

  final String time;
  final int temperature;
  final WeatherCondition condition;
}

class DailyForecast {
  const DailyForecast({
    required this.day,
    required this.condition,
    required this.low,
    required this.high,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
        day: json['day'] as String,
        condition: WeatherCondition.parse(json['condition'] as String?),
        low: (json['low'] as num).round(),
        high: (json['high'] as num).round(),
      );

  final String day;
  final WeatherCondition condition;
  final int low;
  final int high;

  DailyForecast copyWith({WeatherCondition? condition, int? low, int? high}) =>
      DailyForecast(
        day: day,
        condition: condition ?? this.condition,
        low: low ?? this.low,
        high: high ?? this.high,
      );
}

/// Next-day summary shown above the weekly list.
class TomorrowOutlook {
  const TomorrowOutlook({
    required this.temperature,
    required this.label,
    required this.condition,
  });

  final int temperature;
  final String label;
  final WeatherCondition condition;
}

/// Immutable view of everything the screens display at one moment.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.place,
    required this.condition,
    required this.label,
    required this.temperature,
    required this.feelsLike,
    required this.high,
    required this.low,
    required this.humidity,
    required this.windKmh,
    required this.uv,
    required this.hourly,
    required this.weekly,
    required this.tomorrow,
    required this.isSample,
  });

  final Place place;
  final WeatherCondition condition;
  final String label;
  final int temperature;
  final int feelsLike;
  final int high;
  final int low;
  final int humidity;
  final int windKmh;
  final int uv;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> weekly;
  final TomorrowOutlook tomorrow;

  /// True while the data is the bundled offline demo.
  final bool isSample;
}
