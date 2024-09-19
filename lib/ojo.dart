import 'package:cuidar_la_vida/guardado.dart';
import 'package:flutter/material.dart';

void main() => runApp(OjoScreen(dniDatos: const [], pkpersona_app: ''));

class OjoScreen extends StatefulWidget {
  final List<dynamic> dniDatos;
  final String pkpersona_app;

  const OjoScreen(
      {Key? key, required this.dniDatos, required this.pkpersona_app})
      : super(key: key);

  @override
  _OjoScreenState createState() => _OjoScreenState();
}

class _OjoScreenState extends State<OjoScreen> {
  List<Map<String, dynamic>> controles = [];

  @override
  void initState() {
    super.initState();
    _traerControles();
  }

  Future<void> _traerControles() async {
    if (widget.pkpersona_app.isNotEmpty) {
      final result = await traerControles(widget.pkpersona_app);
      setState(() {
        controles = result;
      });
    }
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
          ? Center(child: Text('No posee multas'))
          : ListView.builder(
              itemCount: controles.length,
              itemBuilder: (context, index) {
                final control = controles[index];
                return ListTile(
                  title: Text('Tipo: ${control['tipo']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fecha: ${control['fecha']}'),
                      Text(
                          'Persona: ${controles[index]['pkpersona_app']}'), // Mostrar pkpersona_app u otros datos
                    ],
                  ),
                );
              },
            ),
    );
  }
}
