import 'dart:convert';

import 'package:flutter/material.dart';

import 'screens/station_search_screen.dart';
import 'services/station_service.dart';

import 'package:http/http.dart' as http;

void main() {
  runApp(const RailTrackApp());
}

class RailTrackApp extends StatelessWidget {
  const RailTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RailTrack',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

Future<List<dynamic>> fetchTrains(String stationCode) async {
  final url = Uri.https('api.traini.ac', '/v1/departures/$stationCode', {
    'limit': '5',
  });

  final response = await http.get(url);

  if (response.statusCode != 200) {
    throw Exception('Failed to load train data');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;

  if (json['type'] != 'ok') {
    throw Exception('Train API returned an error');
  }

  return json['data'] as List<dynamic>;
}

String formatTime(String? timestamp) {
  if (timestamp == null || timestamp.length < 16) {
    return 'TBC';
  }
  return timestamp.substring(11, 16);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  RailStation _selectedStation = const RailStation(name: 'Leeds', code: 'LDS');
  late Future<List<dynamic>> trains;

  @override
  void initState() {
    super.initState();
    trains = fetchTrains(_selectedStation.code);
  }

  Future<void> _refreshDepartures() async {
    final stationCode = _selectedStation.code;
    final updatedTrains = fetchTrains(stationCode);
    try {
      await updatedTrains;
    } catch (_) {
      //FutureBuilder will display any API error.
    }
    if (!mounted || _selectedStation.code != stationCode) {
      return;
    }
    setState(() {
      trains = updatedTrains;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(' ${_selectedStation.name} Live Departures'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search Stations',
            onPressed: () async {
              final selectedStation = await Navigator.push<RailStation>(
                context,
                MaterialPageRoute(
                  builder: (context) => const StationSearchScreen(),
                ),
              );
              if (!mounted || selectedStation == null) return;

              setState(() {
                _selectedStation = selectedStation;
                trains = fetchTrains(selectedStation.code);
              });
            },
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: trains,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final departures = snapshot.data ?? [];
          if (departures.isEmpty) {
            return const Center(child: Text('No departures avaliable'));
          }
          return RefreshIndicator(
            onRefresh: _refreshDepartures,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: departures.length,
              itemBuilder: (context, index) {
                final train = departures[index];
                final destination = train['destination']['name'];
                final operator = train['train']['operator']['name'];
                final scheduled = formatTime(train['departs']['scheduled']);
                final estimate = train['departs']['estimate'];
                final rawExpected = estimate?['at'] as String?;
                final expected = formatTime(rawExpected);
                final platform = train['platform']?['number'] ?? 'TBC';
                final delay = train['departs']['delay_minutes'];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Operator: $operator'),
                        Text('Scheduled: $scheduled'),
                        Text('Latest time: $expected'),
                        Text('Platform: $platform'),
                        Text('Delay: ${delay ?? 'Unknown'} minutes'),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
