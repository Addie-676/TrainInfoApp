import 'package:flutter/material.dart';
import '../services/station_service.dart';

class StationSearchScreen extends StatefulWidget{
  const StationSearchScreen({super.key});

  @override State<StationSearchScreen> createState() => 
  _StationSearchScreenState();
}
class _StationSearchScreenState extends State<StationSearchScreen>{

  final TextEditingController _controller = TextEditingController();
  List<RailStation> _stations = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _error;

  Future<void> _search() async {
    final query = _controller.text.trim();

    if (query.length < 2){
      setState((){
        _stations =[];
        _error = 'Enter at least 2 characters.';
      });
      return;
    }
    setState((){
      _isLoading = true;
      _hasSearched = true;
      _stations = [];
      _error = null;
    });

    try {
      final results = await searchStations(query);
      if (!mounted) return;
      setState((){
        _stations = results.take(10).toList();
        _isLoading = false;
      });
    }
    catch (e){
      if (!mounted) return;
      setState((){
        _error = 'Unable to search stations. Please try again.';
        _isLoading = false;
      });
    }
  }
  @override 
  void dispose(){
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(
      title:const Text('Search Stations'),
    ),
    body: Padding(
      padding : const EdgeInsets.all(16),
      child: Column(
        children:[
          TextField(
            controller:_controller,
            decoration:InputDecoration(
              hintText: 'Enter station name...',
              prefixIcon : const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward),
              onPressed:_isLoading ? null:_search,),),
              textInputAction: TextInputAction.search,
              onSubmitted:(_)=> _search(),

            ),
            const SizedBox(height:16),
            if(_isLoading)
            const LinearProgressIndicator(),
            
            if (_error != null)
            Padding(padding:const EdgeInsets.all(8),
            child:Text(
              _error!,
              style: const TextStyle(color:Colors.red),),),
              Expanded(
                child: ListView.builder(
                  itemCount:_stations.length,
                  itemBuilder:(context,index){
                    final station = _stations[index];
                    return ListTile(
                      leading: const Icon(Icons.train),
                      title: Text(station.name),
                      subtitle: Text('CRS: ${station.code}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap:(){
                        Navigator.pop(context,station);
                      }
                      );
                    },
                  ),
                ),
          if(!_isLoading && _error == null && _stations.isEmpty)Text(_hasSearched ? 'No matching stations found.':'Search for a UK railway station.',
           ),
          ],
        ),
      ),
    );
  }
}
