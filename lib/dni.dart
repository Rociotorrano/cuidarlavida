import 'dart:io';

import 'package:cuidar_la_vida/guardado.dart';
import 'package:cuidar_la_vida/listado.dart';
import 'package:cuidar_la_vida/ojo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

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
  bool _mostrarCampos = false;
  bool _camposEditables = true;
  String? pkpersonaApp;
  List<DniDatos> dniDatos = []; // Cambia el tipo de la lista a DniDatos
  Future<void> _consultaDni() async {
    if (dniController.text.trim().isNotEmpty) {
      try {
        final dynamic resultado = await traerDni(dniController.text.trim());

        if (kDebugMode) {
          print('Resultado de la solicitud: $resultado');
        }

        setState(() {
          if (resultado.isNotEmpty && resultado[0] != null) {
            dniDatos = [
              DniDatos(
                nombre: resultado[0]["nombre"] ?? "",
                apellido: resultado[0]["apellido"] ?? "",
                telefono: resultado[0]["telefono"] ?? "",
              ),
            ];

            nombreController.text = dniDatos[0].nombre;
            apellidoController.text = dniDatos[0].apellido;
            telefonoController.text = dniDatos[0].telefono;
            pkpersonaApp = resultado[0]["pkpersona_app"].toString();

            // Hacer campos editables si algún dato está vacío o nulo
            _camposEditables = ![
              resultado[0]["nombre"],
              resultado[0]["apellido"],
              resultado[0]["telefono"],
            ].every((element) => element != null && element.isNotEmpty);

            _mostrarCampos = true;
          } else {
            // No se encontró información, habilitar los campos para que se ingresen manualmente
            _mostrarCampos = true;
            _camposEditables = true;
            nombreController.clear();
            apellidoController.clear();
            telefonoController.clear();
            pkpersonaApp = null;
            _mostrarMensajeGuardado('No se encontró información');
          }
        });
      } catch (e) {
        if (kDebugMode) {
          print('Error en la solicitud: $e');
        }
        _mostrarMensajeGuardado('Error en la solicitud');
      }
    } else {
      _mostrarMensajeGuardado('El DNI no puede estar vacío');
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
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(Icons.menu, color: Colors.white),
              onPressed: () {
                Scaffold.of(context)
                    .openDrawer(); // Open the drawer using a Builder context
              },
            );
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              _confirmarSalida();
            },
            icon: Icon(Icons.logout),
            color: Colors.white,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.lightBlue,
              ),
              child: Image.asset(
                'assets/LOGO_MUNI_2024_BLANCO.jpg',
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: 30),
            ListTile(
              title: Text('Control de Multas'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OjoScreen(
                      dniDatos: dniDatos,
                      pkpersona_app: '', // Pasar la lista dniDatos a OjoScreen
                    ),
                  ),
                ).then((_) {
                  Navigator.pop(
                      context); // Cerrar el drawer después de seleccionar la opción
                });
              },
            ),
          ],
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListadoScreen(
                dniDatos: dniDatos,
              ),
            ),
          );
        },
        backgroundColor: Color(0xFF40A5DD), // Color celeste
        child: Icon(
          Icons.add,
          color: Colors.white, // Color blanco para el símbolo "+"
        ),
      ),
    );
  }

  Future<void> _confirmarSalida() async {
    bool salir = await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Confirmar'),
              content: Text('¿Deseas salir de la aplicación?'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () {
                    exit(0);
                  },
                  child: Text('Salir'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (salir) {
      exit(0);
    }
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
              onPressed: () {
                _consultaDni();
                print('Botón CONSULTAR presionado');
              },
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
              _buildTextField('APELLIDO', apellidoController,
                  readOnly: !_camposEditables),
              SizedBox(height: 20),
              _buildTextField('NOMBRE', nombreController,
                  readOnly: !_camposEditables),
              SizedBox(height: 20),
              _buildTextField('TELEFONO', telefonoController,
                  telefono: true, readOnly: !_camposEditables),
            ],
            SizedBox(height: 20), // Agregamos un espacio para el botón flotante
          ],
        ),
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
      {bool telefono = false, bool readOnly = false}) {
    return TextField(
      controller: controller,
      keyboardType: telefono ? TextInputType.phone : TextInputType.text,
      readOnly: readOnly,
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

class DniDatos {
  final String nombre;
  final String apellido;
  final String telefono;

  DniDatos({
    required this.nombre,
    required this.apellido,
    required this.telefono,
  });

  factory DniDatos.fromJson(Map<String, dynamic> json) {
    return DniDatos(
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      telefono: json['telefono'] ?? '',
    );
  }
}
