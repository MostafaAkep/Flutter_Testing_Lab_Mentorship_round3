import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/utils/temperature_converter.dart';
import 'package:flutter_testing_lab/widgets/weather_display.dart';

void main() {
  group('WeatherData Model Tests', () {
    test('fromJson() parses valid JSON correctly', () {
      final json = {
        'city': 'London',
        'temperature': 15.0,
        'description': 'Rainy',
        'humidity': 85,
        'windSpeed': 8.5,
        'icon': '🌧️',
      };

      final data = WeatherData.fromJson(json);

      expect(data.city, equals('London'));
      expect(data.temperatureCelsius, equals(15.0));
      expect(data.description, equals('Rainy'));
      expect(data.humidity, equals(85));
      expect(data.windSpeed, equals(8.5));
      expect(data.icon, equals('🌧️'));
    });

    test('fromJson() throws Exception on malformed JSON', () {
      final malformedJson = {
        'city': 'Paris',
        // Missing temperature and description
      };

      expect(
        () => WeatherData.fromJson(malformedJson),
        throwsException,
      );
    });

    test('fromJson() gracefully handles null JSON', () {
      expect(
        () => WeatherData.fromJson(null),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Temperature Converter', () {
    test('Celsius to Fahrenheit conversion works correctly', () {
      final fahrenheit = TemperatureConverter.celsiusToFahrenheit(0);
      expect(fahrenheit, closeTo(32, 0.1));
    });

    test('Celsius to Fahrenheit handles negative values', () {
      final fahrenheit = TemperatureConverter.celsiusToFahrenheit(
        -40,
      );
      expect(fahrenheit, equals(-40)); // -40°C == -40°F
    });
  });
}
