  import 'package:flutter/material.dart';
  import 'dart:convert';
  import 'package:http/http.dart' as http;



  const String apiKey = 'eb5109240cc8ccb95193a69ab6c39004';

  void main() => runApp(const WeatherApp());

  class WeatherApp extends StatelessWidget {
    const WeatherApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        debugShowMaterialGrid: false,
        title: 'Weather',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Poppins', // Remove or set as needed if font not configured
          textTheme: const TextTheme(
            titleLarge: TextStyle(
                color: Colors.deepOrange, fontWeight: FontWeight.bold),
            bodyMedium: TextStyle(color: Colors.indigo),
          ),
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        home: const WeatherHomePage(),
        debugShowCheckedModeBanner: false,
      );
    }
  }

  class WeatherHomePage extends StatefulWidget {
    const WeatherHomePage({super.key});

    @override
    State<WeatherHomePage> createState() => _WeatherHomePageState();
  }

  class _WeatherHomePageState extends State<WeatherHomePage> {
    // ---- CITIES LIST ----
    final List<String> cities = [
      'Auckland',
      'Delhi',
      'Islamabad',
      'London',
      'Madinah',
      'Manchester',
      'New York',
      'Paris',
      'Sydney',
      'Vancouver', 
    ];

    String selectedCity = 'Auckland';

    // ---- STATE for API Data ----
    Map<String, dynamic>? liveWeather;
    bool isLoading = false;

    // ---- FETCH WEATHER from OpenWeatherMap API ----
    Future<Map<String, dynamic>?> fetchWeather(String city) async {
      final url =
          'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          return json.decode(response.body);
        }
        return null; // Not found or error
      } catch (e) {
        return null; // Network error
      }
    }

    // ---- INITIALIZE with the default city ----
    @override
    void initState() {
      super.initState();
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        setState(() => isLoading = true);
        liveWeather = await fetchWeather(selectedCity);
        setState(() => isLoading = false);
      });
    }

    @override
    Widget build(BuildContext context) {
      // Optionally, you can adjust gradient/color based on weather data
      List<Color> backgroundGradient = [
        Colors.blue.shade400,
        Colors.grey.shade400
      ];

      return Scaffold(
        appBar: AppBar(
          title: const Text('Weather App'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const Icon(Icons.cloud, color: Colors.blueGrey, size: 32),
        ),
        backgroundColor: Colors.white,
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: backgroundGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ---- DROPDOWN CITY SELECTOR ----
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blueAccent, width: 1.6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedCity,
                    icon: const Icon(Icons.location_on, color: Colors.blueAccent),
                    dropdownColor: Colors.blue[50],
                    style: const TextStyle(
                      color: Colors.indigo,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    onChanged: (String? newValue) async {
                      if (newValue == null) return;
                      setState(() {
                        selectedCity = newValue;
                        isLoading = true;
                      });
                      liveWeather = await fetchWeather(newValue);
                      setState(() => isLoading = false);
                    },
                    items: cities
                        .map((city) => DropdownMenuItem(
                              value: city,
                              child: Row(
                                children: [
                                  Icon(Icons.location_city,
                                      color: Colors.blue[300], size: 24),
                                  const SizedBox(width: 8),
                                  Text(
                                    city,
                                    style: const TextStyle(
                                      color: Colors.indigo,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              _liveWeatherCard(),
            ],
          ),
        ),
      );
    }

    // ---- LIVE WEATHER CARD WIDGET ----
    Widget _liveWeatherCard() {
      if (isLoading) {
        return const Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        );
      }
      if (liveWeather == null || liveWeather!['cod'] != 200) {
        return const Text(
          'No weather data.',
          style: TextStyle(color: Colors.redAccent, fontSize: 20),
        );
      }
      final weather = liveWeather!;
      final main = weather['main'] ?? {};
      final wind = weather['wind'] ?? {};
      final details = (weather['weather'] as List<dynamic>? ?? [{}]).first;
      final iconCode = details['icon'] ?? '01d';
      final temp = main['temp']?.toInt().toString() ?? '-';
      final desc =
          (details['description'] ?? 'N/A').toString().toUpperCase();
      final humidity = main['humidity']?.toString() ?? '-';
      final windSpeed = wind['speed']?.toString() ?? '-';

      return Card(
        elevation: 10,
        color: Colors.white.withOpacity(0.92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 30),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(
                'https://openweathermap.org/img/wn/$iconCode@4x.png',
                width: 76,
                height: 76,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stacktrace) =>
                    const Icon(Icons.cloud, size: 70, color: Colors.blueAccent),
              ),
              const SizedBox(height: 10),
              Text(
                '$temp°C',
                style: const TextStyle(
                    fontSize: 46, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              Text(
                desc,
                style: TextStyle(
                    fontSize: 22,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _infoTile(
                      icon: Icons.water_drop,
                      label: 'Humidity',
                      value: '$humidity%'),
                  _infoTile(
                      icon: Icons.air_rounded,
                      label: 'Wind',
                      value: '$windSpeed km/h'),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // ---- INFO TILE WIDGET FOR CARD ----
    Widget _infoTile(
        {required IconData icon,
        required String label,
        required String value}) {
      return Column(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 26),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black)),
          Text(label,
              style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        ],
      );
    }
  }
