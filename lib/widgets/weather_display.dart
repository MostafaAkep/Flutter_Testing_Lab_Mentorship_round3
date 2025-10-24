import 'package:flutter/material.dart';
import 'package:flutter_testing_lab/utils/temperature_converter.dart';

class WeatherDisplay extends StatefulWidget {
  const WeatherDisplay({super.key});

  @override
  State<WeatherDisplay> createState() => _WeatherDisplayState();
}

class _WeatherDisplayState extends State<WeatherDisplay> {
  WeatherData? _weatherData;
  bool _isLoading = false;
  String? _error;
  bool _useFahrenheit = false;
  String _selectedCity = 'New York';

  final List<String> _cities = [
    'New York',
    'London',
    'Tokyo',
    'Invalid City',
  ];

  /// Simulate an API call that might fail or return invalid data
  Future<Map<String, dynamic>> _fetchWeatherData(String city) async {
    await Future.delayed(const Duration(seconds: 2));

    if (city == 'Invalid City') {
      // simulate a network/server failure
      throw Exception('Failed to load weather data for $city');
    }

    // Simulate different weather data for valid cities
    switch (city) {
      case 'London':
        return {
          'city': city,
          'temperature': 15.0,
          'description': 'Rainy',
          'humidity': 85,
          'windSpeed': 8.5,
          'icon': '🌧️',
        };
      case 'Tokyo':
        return {
          'city': city,
          'temperature': 25.0,
          'description': 'Cloudy',
          'humidity': 70,
          'windSpeed': 5.2,
          'icon': '☁️',
        };
      case 'New York':
      default:
        return {
          'city': city,
          'temperature': 22.5,
          'description': 'Sunny',
          'humidity': 65,
          'windSpeed': 12.3,
          'icon': '☀️',
        };
    }
  }

  /// Main weather loading logic with error handling
  Future<void> _loadWeather() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _fetchWeatherData(_selectedCity);

      // Validate JSON structure
      if (!data.containsKey('city') ||
          !data.containsKey('temperature') ||
          !data.containsKey('description')) {
        throw const FormatException(
          'Missing required weather fields',
        );
      }

      // Parse into WeatherData model safely
      final weather = WeatherData.fromJson(data);

      if (!mounted) return;
      setState(() {
        _weatherData = weather;
        _isLoading = false;
      });
    } on FormatException catch (e) {
      _handleError('Data format error: ${e.message}');
    } on Exception catch (e) {
      _handleError('Error: ${e.toString()}');
    } catch (e) {
      _handleError('Unexpected error: $e');
    }
  }

  /// A helper function to centralize error state handling and snackbar message
  void _handleError(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _isLoading = false;
      _weatherData = null;
    });

    // Show a temporary snackbar for user feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // City selection
          Row(
            children: [
              const Text('City: '),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedCity,
                  isExpanded: true,
                  items: _cities.map((city) {
                    return DropdownMenuItem(
                      value: city,
                      child: Text(city),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCity = value;
                      });
                      _loadWeather();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _loadWeather,
                child: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Temperature unit toggle
          Row(
            children: [
              const Text('Temperature Unit:'),
              const SizedBox(width: 10),
              Switch(
                value: _useFahrenheit,
                onChanged: (value) {
                  setState(() {
                    _useFahrenheit = value;
                  });
                },
              ),
              Text(_useFahrenheit ? 'Fahrenheit' : 'Celsius'),
            ],
          ),
          const SizedBox(height: 16),

          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            Column(
              children: [
                Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _loadWeather,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            )
          else if (_weatherData != null)
            _buildWeatherCard(_weatherData!),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(WeatherData weather) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  weather.icon,
                  style: const TextStyle(fontSize: 48),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weather.city,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        weather.description,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                _useFahrenheit
                    ? '${TemperatureConverter.celsiusToFahrenheit(weather.temperatureCelsius).toStringAsFixed(1)}°F'
                    : '${weather.temperatureCelsius.toStringAsFixed(1)}°C',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildWeatherDetail(
                  'Humidity',
                  '${weather.humidity}%',
                  Icons.water_drop,
                ),
                _buildWeatherDetail(
                  'Wind Speed',
                  '${weather.windSpeed} km/h',
                  Icons.air,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 32),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Data Model with robust error handling
class WeatherData {
  final String city;
  final double temperatureCelsius;
  final String description;
  final int humidity;
  final double windSpeed;
  final String icon;

  WeatherData({
    required this.city,
    required this.temperatureCelsius,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
  });

  factory WeatherData.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      throw const FormatException('Invalid JSON: null');
    }

    try {
      // Check for missing required fields
      final requiredKeys = [
        'city',
        'temperature',
        'description',
        'humidity',
        'windSpeed',
        'icon',
      ];

      for (final key in requiredKeys) {
        if (!json.containsKey(key)) {
          throw FormatException('Missing required key: $key');
        }
      }

      // Parse and return data
      return WeatherData(
        city: json['city'] as String,
        temperatureCelsius: (json['temperature'] as num).toDouble(),
        description: json['description'] as String,
        humidity: json['humidity'] as int,
        windSpeed: (json['windSpeed'] as num).toDouble(),
        icon: json['icon'] as String,
      );
    } catch (e) {
      throw FormatException('Failed to parse WeatherData: $e');
    }
  }
}
