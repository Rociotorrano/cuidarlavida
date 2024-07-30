import 'package:flutter/material.dart';

import 'listado.dart';

void main() {
  runApp(Dni());
}

class Dni extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DNI(),
    );
  }
}

class DNI extends StatefulWidget {
  @override
  _DNIState createState() => _DNIState();
}

class _DNIState extends State<DNI> {
  final TextEditingController dniController = TextEditingController();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ingresar Datos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text('DNI: '),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: dniController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Ingrese el DNI',
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('Apellido:'),
            TextField(
              controller: apellidoController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Ingrese el Apellido',
              ),
            ),
            SizedBox(height: 20),
            Text('Nombre:'),
            TextField(
              controller: nombreController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Ingrese el Nombre',
              ),
            ),
            SizedBox(height: 20),
            Text('Teléfono:'),
            TextField(
              controller: telefonoController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Ingrese el Teléfono',
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ListadoScreen()),
          );
        },
        backgroundColor: Colors.lightBlue,
        child: Icon(Icons.add),
      ),
    );
  }
}
