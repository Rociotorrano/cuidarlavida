import 'package:flutter/material.dart';

class OjoScreen extends StatelessWidget {
  final String dni;
  final List<dynamic> infracciones;

  OjoScreen({required this.dni, required this.infracciones});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> infraccionesData = infracciones
        .where(
            (item) => item['control'] != null) // Filtra solo las infracciones
        .map((item) => {
              'control': item['control'],
              'fecha': item['fecha'],
              'latitud': item['latitud'],
              'longitud': item['longitud'],
            })
        .toList();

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
        child: Column(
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
              ...infraccionesData.map((item) => ListTile(
                    title: Text('Control: ${item['control']}'),
                    subtitle: Text('Fecha: ${item['fecha']}'),
                    trailing: Text(
                        'Lat: ${item['latitud']} - Lon: ${item['longitud']}'),
                  ))
            else
              Center(child: Text('No posee infracciones')),
          ],
        ),
      ),
    );
  }
}
