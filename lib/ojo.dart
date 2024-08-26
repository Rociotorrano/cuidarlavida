import 'package:cuidar_la_vida/guardado.dart';
import 'package:flutter/material.dart';

class OjoScreen extends StatefulWidget {
  final String pkpersonaApp;

  OjoScreen({required this.pkpersonaApp});

  @override
  _OjoScreenState createState() => _OjoScreenState();
}

class _OjoScreenState extends State<OjoScreen> {
  List<Map<String, dynamic>> controles = [];

  @override
  void initState() {
    super.initState();
    _cargarControles();
  }

  Future<void> _cargarControles() async {
    final resultado = await traerControles(widget.pkpersonaApp);
    setState(() {
      controles = resultado;
    });
  }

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
      body: controles.isEmpty
          ? Center(child: Text('No hay multas asociadas a este DNI.'))
          : ListView.builder(
              itemCount: controles.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text('Multa: ${controles[index]['control']}'),
                  subtitle: Text('Fecha: ${controles[index]['fecha']}'),
                  // Puedes agregar más detalles según lo necesites
                );
              },
            ),
    );
  }
}
