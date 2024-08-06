import 'dart:io';

import 'package:cuidar_la_vida/guardado.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'listado.dart';

void main() {
  runApp(DNI());
}

class DNI extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DniScreen(),
    );
  }
}

class DniScreen extends StatefulWidget {
  @override
  _DniScreenState createState() => _DniScreenState();
}

class _DniScreenState extends State<DniScreen> {
  final TextEditingController dniController = TextEditingController();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();
  List<dynamic> dniDatos = [];
  bool _mostrarCampos = false;
  bool _mostrarNombre = false;

  Future<void> _consultaDni() async {
    setState(() {
      _mostrarNombre = true;
    });

    try {
      final List<dynamic> resultado = await traerDni(dniController.text);
      if (kDebugMode) {
        print('Resultado de la solicitud: $resultado');
      }

      if (resultado.isNotEmpty) {
        setState(() {
          dniDatos = resultado;
          apellidoController.text = dniDatos[0]["apellido"] ?? "";
          nombreController.text = dniDatos[0]["nombre"] ?? "";
          telefonoController.text = dniDatos[0]["telefono"] ?? "";

          _mostrarCampos = true; //  variable para mostrar los campos
        });
      } else {
        _mostrarMensajeGuardado('NO SE ENCONTRO INFORMACIÓN');
        setState(() {
          dniDatos = [];
          apellidoController.clear();
          nombreController.clear();
          telefonoController.clear();
          _mostrarCampos = true; // muestra los campos para entrada manual
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error en la solicitud: $e');
      }
      _mostrarMensajeGuardado('Error en la solicitud. Inténtelo de nuevo.');
    }
  }

  Future<void> _mostrarMensajeGuardado(String mensaje) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: _buildAppBar(size, texto),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  AppBar _buildAppBar(Size size, TextTheme texto) {
    return AppBar(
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
          onPressed: () => exit(0),
          icon: Icon(Icons.logout),
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Container(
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
              onPressed: _consultaDni,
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
            if (_mostrarCampos) ...[
              _buildTextField('APELLIDO', apellidoController),
              SizedBox(height: 20),
              _buildTextField('NOMBRE', nombreController),
              SizedBox(height: 20),
              _buildTextField('TELEFONO', telefonoController, telefono: true),
            ],
          ],
        ),
      ),
    );
  }

  FloatingActionButton _buildFloatingActionButton() {
    return FloatingActionButton(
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
    return TextField(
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
    );
  }
}
