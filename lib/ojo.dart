import 'package:cuidar_la_vida/guardado.dart';
import 'package:flutter/material.dart';

class OjoScreen extends StatefulWidget {
  final String dni;
  final String fktipo_control;

  OjoScreen(
      {required this.dni,
      required this.fktipo_control,
      required List infracciones});

  @override
  _OjoScreenState createState() => _OjoScreenState();
}

class _OjoScreenState extends State<OjoScreen> {
  late Future<List<dynamic>> _infraccionesFuture;

  @override
  void initState() {
    super.initState();
    _infraccionesFuture = tipoControles(widget.fktipo_control);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF40A5DD),
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<dynamic>>(
          future: _infraccionesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error al cargar los datos'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('No posee infracciones'));
            } else {
              final List<Map<String, dynamic>> infraccionesData = snapshot.data!
                  .where((item) => item['control'] != null)
                  .map((item) => {
                        'control': item['control'],
                        'fecha': item['fecha'],
                        'latitud': item['latitud'],
                        'longitud': item['longitud'],
                      })
                  .toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: 16),
                  Text(
                    infraccionesData.isNotEmpty
                        ? 'Tiene ${infraccionesData.length} infracción(es)'
                        : '',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 16),
                  if (infraccionesData.isNotEmpty)
                    Expanded(
                      child: ListView.builder(
                        itemCount: infraccionesData.length,
                        itemBuilder: (context, index) {
                          final item = infraccionesData[index];
                          return ListTile(
                            title: Text('Control: ${item['control']}'),
                            subtitle: Text('Fecha: ${item['fecha']}'),
                            trailing: Text(
                                'Lat: ${item['latitud']} - Lon: ${item['longitud']}'),
                          );
                        },
                      ),
                    ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}
