import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'guardado.dart';
import 'verfotolistado.dart';

void main() => runApp(ListadoApp());

class ListadoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ListadoScreen(),
    );
  }
}

class ListadoScreen extends StatefulWidget {
  @override
  _ListadoScreenState createState() => _ListadoScreenState();
}

class ListadoData extends ChangeNotifier {
  File? _foto;
  String _pkpersona_app = '';
  String _pkmoto_app = '';
  String _latitud = '';
  String _longitud = '';

  File? get foto => _foto;
  String get pkpersona_app => _pkpersona_app;
  String get pkmoto_app => _pkmoto_app;
  String get latitud => _latitud;
  String get longitud => _longitud;

  void setDatos(String pkpersona_app, String pkmoto_app, String latitud,
      String longitud, String foto) {
    _pkpersona_app = pkpersona_app;
    _pkmoto_app = pkmoto_app;
    _latitud = latitud;
    _longitud = longitud;
    _foto = File(foto);
    notifyListeners();
  }

  void setFoto(File foto) {
    _foto = foto;
    notifyListeners();
  }
}

class _ListadoScreenState extends State<ListadoScreen> {
  String pkpersona_app = '';
  String pkmoto_app = '';
  String latitud = '';
  String longitud = '';
  File? image;
  List<dynamic> infraccionesDatos = [];
  String dni = '';
  String pkcontrol_moto = '';

  final List<Item> items = [
    Item(name: 'Casco'),
    Item(name: 'Registro'),
    Item(name: 'Seguro'),
    Item(name: 'Licencia'),
  ];

  final TextEditingController dominioController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController cilindradaController = TextEditingController();
  bool _mostrarCampos = false;
  bool _camposEditables = true;

  Future<void> _cargarInfracciones() async {
    try {
      final List<dynamic> resultado = await traerControles(dni);
      setState(() {
        infraccionesDatos = resultado;
      });
    } catch (e) {
      print('Error al cargar infracciones: $e');
    }
  }

  Future<void> _sacarFoto(int index) async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      File file = File(image.path);
      setState(() {
        this.image = file; // Actualiza la variable image
        if (infraccionesDatos[index]['fotos'] == null) {
          infraccionesDatos[index]['fotos'] = <File>[];
        }
        infraccionesDatos[index]['fotos'].add(file);
      });
    }
  }

  Future<void> _consultaDominio() async {
    try {
      final List<dynamic> resultado =
          await traerDominioMoto(dominioController.text);

      print('Resultado de la consulta: $resultado');

      if (resultado.isNotEmpty) {
        setState(() {
          marcaController.text = resultado[0]["marca"] ?? "";
          modeloController.text = resultado[0]["modelo"] ?? "";
          cilindradaController.text = resultado[0]["cilindrada"] ?? "";
          _mostrarCampos = true;
          _camposEditables = false; // Hacer los campos no editables
        });
      } else {
        _mostrarMensajeGuardado('No se encontro información');
        setState(() {
          _mostrarCampos = true;
          _camposEditables = true; // Hacer los campos editables
          marcaController.clear();
          modeloController.clear();
          cilindradaController.clear();
        });
      }
    } catch (e) {
      print('Error en la solicitud: $e');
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

  void _seleccionInfracciones() {
    for (var item in items) {
      item.infracciones = item.isSelected == true ? 1 : 0;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: _buildAppBar(texto, size),
      body: _buildBody(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  AppBar _buildAppBar(TextTheme texto, Size size) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFF40A5DD),
      centerTitle: true,
      toolbarHeight: 150.0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Text(
        'LISTADO',
        style: size.width >= 400
            ? texto.headlineLarge!
                .copyWith(color: Colors.white, fontWeight: FontWeight.bold)
            : texto.headlineSmall!
                .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: infraccionesDatos.length,
            itemBuilder: (BuildContext context, int index) {
              final infraccion = infraccionesDatos[index];
              return Card(
                elevation: 3.0,
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Control: ${infraccion["control"]}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Fecha: ${infraccion["fecha"]}'),
                      Text('Latitud: ${infraccion["latitud"]}'),
                      Text('Longitud: ${infraccion["longitud"]}'),
                      const SizedBox(height: 8),
                      _buildActions(index),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActions(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.camera_alt, color: Colors.blue),
            onPressed: () {
              _sacarFoto(index);
            },
          ),
          IconButton(
            icon: Icon(Icons.image, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VerFotoListado(
                    pkcontrol_moto:
                        infraccionesDatos[index]["pkcontrol_moto"].toString(),
                    fotos: infraccionesDatos[index]['fotos']
                            ?.map<File>((path) => File(path))
                            .toList() ??
                        [],
                  ),
                ),
              );
            },
          ),
          Spacer(),
          ElevatedButton(
            style: ButtonStyle(
              backgroundColor:
                  MaterialStateProperty.all(const Color(0xFF40A5DD)),
              shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
              minimumSize: MaterialStateProperty.all(const Size(150, 40)),
            ),
            onPressed: () async {
              if (image == null) {
                _mostrarMensajeGuardado(
                    'Por favor, tome una foto antes de guardar.');
                return;
              }

              // GUARDA LA INFORMACIÓN
              cargarFotoControlMoto(pkcontrol_moto, image!);
              cargarControlMoto(
                  context, pkpersona_app, pkmoto_app, latitud, longitud, 1);
              _mostrarMensajeGuardado('Guardado con Éxito');
            },
            child: const Text(
              'GUARDAR',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class Item {
  String name;
  bool isSelected;
  int infracciones;

  Item({
    required this.name,
    this.isSelected = false,
    this.infracciones = 0,
  });
}
