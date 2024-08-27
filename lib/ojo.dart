import 'package:flutter/material.dart';

void main() => runApp(OjoScreen(dniDatos: const []));

class OjoScreen extends StatelessWidget {
  final List<dynamic> dniDatos;

  const OjoScreen({Key? key, required this.dniDatos}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF40A5DD),
        title: Text(
          'Control de Multas',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),
      body: dniDatos.isEmpty
          ? Center(child: Text('No posee multas.'))
          : ListView.builder(
              itemCount: dniDatos.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text('Multa: ${dniDatos[index]['control']}'),
                  subtitle: Text('Fecha: ${dniDatos[index]['fecha']}'),
                  // Puedes agregar más detalles según lo necesites
                );
              },
            ),
    );
  }
}
