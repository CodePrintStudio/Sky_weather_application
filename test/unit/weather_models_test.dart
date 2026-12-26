import 'package:flutter_test/flutter_test.dart';
import 'package:sky_weather/features/weather/models/weather_condition.dart';
import 'package:sky_weather/features/weather/models/weather_models.dart';

void main() {
  group('labels', () {
    test('temperature and high/low', () {
      expect(temperatureLabel(29), '29°');
      expect(temperatureLabel(-3), '-3°');
      expect(highLowLabel(32, 24), 'H 32° • L 24°');
    });

    test('atmosphere notes match the reference', () {
      expect(humidityNote(70), 'Comfort');
      expect(humidityNote(92), 'Humid');
      expect(humidityNote(30), 'Dry');
      expect(windNote(8), 'Gentle breeze');
      expect(windNote(5), 'Light air');
      expect(windNote(14), 'Moderate breeze');
      expect(uvNote(7), 'Protection');
      expect(uvNote(0), 'No risk');
      expect(uvNote(2), 'Low');
      expect(uvNote(3), 'Moderate');
    });

    test('range fractions use a shared 22 to 35 scale', () {
      final r = rangeFractions(24, 32);
      expect(r.start, closeTo(0.154, 0.001));
      expect(r.end, closeTo(0.769, 0.001));
      final clamped = rangeFractions(10, 50);
      expect(clamped.start, 0);
      expect(clamped.end, 1);
    });
  });

  group('WeatherCondition', () {
    test('parse falls back to cloudy for unknown values', () {
      expect(WeatherCondition.parse('rain'), WeatherCondition.rain);
      expect(WeatherCondition.parse('hail'), WeatherCondition.cloudy);
      expect(WeatherCondition.parse(null), WeatherCondition.cloudy);
    });

    test('maps every condition to one of the four bundled heroes', () {
      expect(WeatherCondition.sunny.heroAsset, 'assets/images/kl_sunny.png');
      expect(WeatherCondition.partly.heroAsset, 'assets/images/kl_sunny.png');
      expect(WeatherCondition.cloudy.heroAsset, 'assets/images/kl_cloudy.png');
      expect(WeatherCondition.rain.heroAsset, 'assets/images/kl_rain.png');
      expect(WeatherCondition.night.heroAsset, 'assets/images/kl_night.png');
    });
  });

  group('JSON parsing', () {
    test('hourly, daily and place', () {
      final h = HourlyForecast.fromJson(
          {'time': '1 PM', 'temperature': 31, 'condition': 'cloudy'});
      expect(h.time, '1 PM');
      expect(h.temperature, 31);
      expect(h.condition, WeatherCondition.cloudy);

      final d = DailyForecast.fromJson(
          {'day': 'Sun', 'condition': 'rain', 'low': 23, 'high': 29});
      expect((d.day, d.low, d.high), ('Sun', 23, 29));

      final p = Place.fromJson({
        'city': 'Dubai',
        'country': 'United Arab Emirates',
        'temperature': 24,
        'condition': 'sunny',
      });
      expect(p.city, 'Dubai');
      expect(p.utcOffsetMinutes, 0);
    });

    test('missing required field throws', () {
      expect(() => DailyForecast.fromJson({'day': 'Sun'}), throwsA(anything));
    });
  });
}
