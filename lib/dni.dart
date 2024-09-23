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
  bool _mostrarOpciones2 = true;
  bool _mostrarBotones = false;
  bool _mostrarCampos = true;
  bool _camposEditables = false;
  String? dni;
  String? pkpersona_app;
  List<DniDatos> dniDatos = [];

  Future<void> _consultarDni() async {
    // Vaciar los campos antes de realizar la consulta
    setState(() {
      nombreController.text = '';
      apellidoController.text = '';
      telefonoController.text = '';

      _camposEditables = false; // Por defecto los campos no son editables
      _mostrarOpciones2 = false; // Ocultar opciones hasta obtener resultados
      _mostrarBotones = false; // Ocultar botones hasta obtener resultados
    });

    if (dniController.text.trim().isNotEmpty) {
      print('USANDO DATOS DEL CONTROLADOR');
      try {
        final dynamic resultado = await traerDni(dniController.text.trim());
        if (kDebugMode) {
          print('Resultado de la solicitud: $resultado');
        }

        // Procesar el resultado si no está vacío
        if (resultado.isNotEmpty) {
          setState(() {
            // Asumimos que resultado es una lista con un único objeto JSON
            final datos = resultado.first as Map<String,
                dynamic>; // Asegúrate de que el primer ítem sea un Map
            if (datos.isNotEmpty) {
              dniDatos = [DniDatos.fromJson(datos)];
            }

            // Actualizar los campos de texto con los datos del JSON
            nombreController.text = datos['nombre'] ?? '';
            apellidoController.text = datos['apellido'] ?? '';
            telefonoController.text = datos['telefono'] ?? '';
            dniController.text = datos['dni'] ?? '';

            // Deshabilitar edición si se encuentran datos
            _camposEditables = false;
            _mostrarBotones = true;
            _mostrarOpciones2 = true;
          });
        } else {
          setState(() {
            DniDatos nuevoDniDatos = DniDatos(
              infracciones: [],
              pkpersonaApp: 0,
              dni: dniController.text, // Asignar el valor del dniController
              apellido: '',

              nombre: '', // Puedes asignar valores predeterminados o vacíos
              telefono: '',

              eliminado: 0,
            );
            dniDatos = [nuevoDniDatos];
            print("DNI ENTRA ACA DALE PUTO $dniDatos");
            // Hacer los campos editables si no se encuentran datos
            _camposEditables = true;
            _mostrarBotones = false;
            _mostrarMensajeGuardado('NO SE ENCONTRO INFORMACIÓN');
          });
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error en la solicitud : $e');
        }
        // Maneja el error de acuerdo a tus necesidades
      }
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
                      pkpersona_app: pkpersona_app ??
                          '', // Pasar la lista dniDatos a OjoScreen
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
          print("antes de mandar $dniDatos");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListadoScreen(
                dniDatos: dniDatos,
                dni: dniController.text,
                nombre: nombreController.text,
                apellido: apellidoController.text,
                telefono: telefonoController.text,
                cantidad: '',
                fktipoControl: '',
                pkpersonaApp: '',
              ),
            ),
          );
        },
        backgroundColor: Color(0xFF40A5DD),
        child: Icon(
          Icons.add,
          color: Colors.white,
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
                _consultarDni();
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

class Infraccion {
  final int cantidad;
  final int fktipo_control;

  Infraccion({
    required this.cantidad,
    required this.fktipo_control,
  });

  factory Infraccion.fromJson(Map<String, dynamic> json) {
    return Infraccion(
      cantidad: json['cantidad'] ?? 0,
      fktipo_control: json['fktipo_control'] ?? 0,
    );
  }
}

class DniDatos {
  final List<Infraccion> infracciones;
  int pkpersonaApp;
  String dni;
  final String apellido;
  final String nombre;
  final String telefono;
  final int eliminado;

  DniDatos({
    required this.infracciones,
    required this.pkpersonaApp,
    required this.dni,
    required this.apellido,
    required this.nombre,
    required this.telefono,
    required this.eliminado,
  });

  factory DniDatos.fromJson(Map<String, dynamic> json) {
    var infraccionesJson = json['infracciones'] as List<dynamic>;
    List<Infraccion> infraccionesList = infraccionesJson
        .map((i) => Infraccion.fromJson(i as Map<String, dynamic>))
        .toList();

    return DniDatos(
      infracciones: infraccionesList,
      pkpersonaApp: json['pkpersona_app'] ?? 0,
      dni: json['dni'] ?? '',
      apellido: json['apellido'] ?? '',
      nombre: json['nombre'] ?? '',
      telefono: json['telefono'] ?? '',
      eliminado: json['eliminado'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'infracciones': infracciones,
      'pkpersona_app': pkpersonaApp,
      'dni': dni,
      'apellido': apellido,
      'nombre': nombre,
      'telefono': telefono,
      'eliminado': eliminado,
    };
  }
}
