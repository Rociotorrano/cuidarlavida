import 'dart:io';

import 'package:cuidar_la_vida/guardado.dart';
import 'package:cuidar_la_vida/listado.dart';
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
  bool _camposRequeridos = false;
  String? dni;
  String? pkpersona_app;
  List<DniDatos> dniDatos = [];
  bool _dniValido = false; // Nueva variable para controlar la validez del DNI

  Future<void> _consultarDni() async {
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

        if (resultado.isNotEmpty) {
          setState(() {
            final datos = resultado.first as Map<String, dynamic>;
            if (kDebugMode) {}
            if (datos.isNotEmpty) {
              dniDatos = [DniDatos.fromJson(datos)];
            }

            // Actualizar los campos de texto con los datos del JSON
            nombreController.text = datos['nombre'] ?? '';
            apellidoController.text = datos['apellido'] ?? '';
            telefonoController.text = datos['telefono'] ?? '';

            // dniController.text = datos['dni'] ?? '';

            _camposEditables = false;
            _mostrarBotones = true;
            _mostrarOpciones2 = true;
            _camposRequeridos =
                false; // No son requeridos si se encontró información
          });
        } else {
          setState(() {
            DniDatos nuevoDniDatos = DniDatos(
              infracciones: [],
              pkpersonaApp: '',
              dni: dniController.text,
              apellido: '',
              nombre: '',
              telefono: '',
              eliminado: false,
            );
            dniDatos = [nuevoDniDatos];
            _camposEditables = true;
            _mostrarBotones = false;
            _camposRequeridos = true; // Marcar campos como requeridos
            _mostrarMensajeGuardado(
                'No se encontró información, por favor ingrese los datos para continuar');
          });
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error en la solicitud : $e');
        }
      }
    }
  }

  void initState() {
    super.initState();
    apellidoController.addListener(() => _validarCampos());
    nombreController.addListener(() => _validarCampos());
    telefonoController.addListener(() => _validarCampos());
  }

  void _validarCampos() {
    setState(() {
      _camposRequeridos = dniController.text.trim().isEmpty ||
          apellidoController.text.trim().isEmpty ||
          nombreController.text.trim().isEmpty ||
          telefonoController.text.trim().isEmpty;
    });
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
    // Actualizar la validez del DNI al construir el widget
    _dniValido = dniController.text.trim().isNotEmpty;
    _camposRequeridos = dniController.text.trim().isNotEmpty;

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
              _confirmarSalida();
            },
            icon: Icon(Icons.logout),
            color: Colors.white,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _dniValido &&
                _camposRequeridos // Habilitar solo si el DNI y campos requeries válido
            ? () {
                int? telefonoFinalito = int.tryParse(telefonoController
                    .text); // Asegúrate de que el teléfono sea numérico
                if (telefonoFinalito == null) {
                  return; // Salir si el teléfono no es válido
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListadoScreen(
                      dniDatos: dniDatos,
                      dni: dniController.text,
                      nombre: nombreController.text,
                      apellido: apellidoController.text,
                      telefono: telefonoFinalito,
                      cantidad: '',
                      fktipoControl: '',
                      pkpersonaApp: '',
                    ),
                  ),
                );
              }
            : null, // Deshabilitar si el DNI no es válido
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
            if (!_dniValido) // Mostrar mensaje si el DNI no es válido
              Text(
                '(*requerido)',
                style: TextStyle(color: Colors.red),
              ),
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
              _buildTextFieldWithRequired('APELLIDO', apellidoController),
              SizedBox(height: 20),
              _buildTextFieldWithRequired('NOMBRE', nombreController),
              SizedBox(height: 20),
              _buildTextFieldWithRequired('TELEFONO', telefonoController,
                  isTelefono: true),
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
        labelStyle: TextStyle(color: Colors.black),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isTelefono = false, required bool required}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: TextStyle(color: Colors.black)),
        TextField(
          controller: controller,
          keyboardType: isTelefono
              ? TextInputType.phone // Cambiar a TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            border: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: Colors.lightBlue), // Cambiar a celeste
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextFieldWithRequired(
      String label, TextEditingController controller,
      {bool isTelefono = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(label, controller,
            isTelefono: isTelefono, required: _camposRequeridos),
        if (_camposRequeridos) // Mostrar mensaje si el campo es requerido
          Text(
            '(*requerido)',
            style: TextStyle(
                color: Colors.red, fontSize: 12), // Tamaño más pequeño
          ),
      ],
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
  String pkpersonaApp;
  String dni;
  final String apellido;
  final String nombre;
  String telefono;
  final bool eliminado;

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
      pkpersonaApp: json['pkpersona_app'].toString(),
      dni: json['dni'].toString(),
      apellido: json['apellido'].toString(),
      nombre: json['nombre'].toString(),
      telefono: json['telefono'].toString(),
      eliminado: json['eliminado'] == 1,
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
