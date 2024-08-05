import 'dart:io';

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
    final texto = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF40A5DD),
        centerTitle: true,
        toolbarHeight: 150.0,
        title: Text(
          'DATOS',
          style: size.width >= 400
              ? texto.headlineLarge!
                  .copyWith(color: Colors.white, fontWeight: FontWeight.bold)
              : texto.headlineSmall!
                  .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              exit(0); // Icono de cerrar sesión
            },
            icon: Icon(Icons.logout),
            color: Colors.white,
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        width: double.infinity,
        height: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              SizedBox(height: 20),
              _buildDniField(),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {},
                child: Text(
                  'CONSULTAR',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              SizedBox(height: 20),
              _buildTextField('APELLIDO:', apellidoController),
              SizedBox(height: 20),
              _buildTextField('NOMBRE:', nombreController),
              SizedBox(height: 20),
              _buildTextField('TELEFONO:', telefonoController, telefono: true),
            ],
          ),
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
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDniField() {
    return TextField(
      controller: dniController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'INGRESAR DNI',
        labelStyle: TextStyle(color: Colors.lightBlue),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.lightBlue),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.lightBlue),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool telefono = false}) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: telefono ? TextInputType.phone : TextInputType.text,
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: Colors.lightBlue),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.lightBlue),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.lightBlue),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
