//ME TIENE QUE MOSTRAR LAS INFRACCIONES QUE TIENE, CUANTAS, DONDE Y CUANDO

import 'package:flutter/material.dart';

class OjoScreen extends StatelessWidget {
  final String dni;
  final bool? tieneInfracciones;

  OjoScreen({required this.dni, required this.tieneInfracciones});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        iconTheme: IconThemeData(
          color:
              Colors.white, // Cambia el color del ícono de retroceso a blanco
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(height: 16),
            Text(
              tieneInfracciones == true
                  ? 'Tiene infracciones'
                  : 'No tiene infracciones',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
