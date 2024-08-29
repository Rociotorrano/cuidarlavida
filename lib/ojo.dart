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
    _controles();
  }

  Future<void> _controles() async {
    List<Map<String, dynamic>> fetchedControles =
        await traerControles(widget.pkpersona_app);
    setState(() {
      controles = fetchedControles;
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
          ? Center(child: Text('No posee multas'))
          : ListView.builder(
              itemCount: controles.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text('Multa: ${controles[index]['control']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fecha: ${controles[index]['fecha']}'),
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
