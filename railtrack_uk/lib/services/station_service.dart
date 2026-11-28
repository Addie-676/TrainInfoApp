import 'dart:convert';
import 'package:http/http.dart' as http;

class RailStation{
  final String name;
  final String code;

  const RailStation({
    required this.name,
    required this.code,
  });
}

Future<List<RailStation>> searchStations(String query) async {
  final searchQuery = query.trim();

  if (searchQuery.length < 2){
    return [];
  }

  final url = Uri.https('api.traini.ac','/v1/stations',{'q':searchQuery},);

  final response = await http.get(url).timeout(const Duration(seconds: 10),);

  if (response.statusCode !=200){
    throw Exception('Failed to search railway stations');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;

  if (json['type'] != 'ok'){
    throw Exception('Station search API returned an error');
  }

  final data = json['data'] as Map<String, dynamic>;
  
  final matches = data['matches'] as List<dynamic>;

  return matches
  .whereType<Map<String,dynamic>>()
  .where((station)=> 
        station['type'] == 'station'&&
        station['name'] is String &&
        station ['crs'] is String)
        .map((station) => RailStation(
          name:station['name'] as String,
          code: station['crs'] as String,)).toList();
}


