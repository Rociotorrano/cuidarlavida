import 'dart:io';

import 'package:cuidar_la_vida/dni.dart';
import 'package:cuidar_la_vida/verfotolistado.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'guardado.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ListadoData(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Listado App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: ListadoScreen(
        dniDatos: [],
        dni: '',
        nombre: '',
        apellido: '',
        telefono: '',
      ),
    );
  }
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

class ListadoScreen extends StatefulWidget {
  final List<dynamic> dniDatos;
  final String dni;
  final String nombre;
  final String apellido;
  final String telefono;

  ListadoScreen({
    required this.dniDatos,
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.telefono,
  });

  @override
  _ListadoScreenState createState() => _ListadoScreenState();
}

class _ListadoScreenState extends State<ListadoScreen> {
  String pkcontrol_moto = '';
  String fktipo_control = '';
  String pkpersona_app = '';
  String pkmoto_app = '';
  String latitud = '';
  String longitud = '';
  String apellido = '';
  String nombre = '';
  int telefono = 0;
  File? image;
  List<File> infraccionesDatos = [];
  final TextEditingController dominioController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController cilindradaController = TextEditingController();

  final List<Item> items = [
    Item(name: 'Casco'),
    Item(name: 'Registro'),
    Item(name: 'Seguro'),
    Item(name: 'Licencia'),
  ];

  @override
  void initState() {
    super.initState();

    // Initialize using widget data
    if (widget.dniDatos.isNotEmpty &&
        widget.dniDatos[0] is Map<String, dynamic>) {
      final datos = widget.dniDatos[0] as Map<String, dynamic>;
      pkpersona_app = (datos['pkpersona_app'] ?? '').toString();
      pkmoto_app = (datos['pkmoto_app'] ?? '').toString();
      latitud = (datos['latitud'] ?? '').toString();
      longitud = (datos['longitud'] ?? '').toString();
    }

    // Use the data passed from DniScreen
    apellido = widget.apellido;
    nombre = widget.nombre;
    telefono = int.tryParse(widget.telefono) ?? 0;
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
        });
      } else {
        setState(() {
          marcaController.clear();
          modeloController.clear();
          cilindradaController.clear();
          _mostrarMensajeGuardado('No se encontró información');
        });
      }
    } catch (e) {
      print('Error en la solicitud: $e');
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

  Future<void> _sacarFoto(int index) async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      File file = File(image.path);
      setState(() {
        infraccionesDatos.add(file);
      });
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _guardarTipoControles() async {
    // Filter items marked with "No" (infracciones == 1)
    List<Item> itemsMarcadosNo =
        items.where((item) => item.infracciones == 1).toList();

    if (itemsMarcadosNo.isEmpty) {
      print('No hay infracciones marcadas con "No" para guardar.');
      return;
    }

    // Iterate over the filtered items and call tipoControles
    for (var item in itemsMarcadosNo) {
      try {
        // Assuming `item.name` is used as `fktipo_control` in `tipoControles`
        await tipoControles(item.name);
        print('Guardado tipo de control: ${item.name}');
      } catch (e) {
        print('Error al guardar tipo de control (${item.name}): $e');
      }
    }
  }

  Future<void> _guardarDatos() async {
    if (infraccionesDatos.isEmpty) {
      if (mounted) {
        _mostrarMensaje("Por favor, primero tome una foto antes de guardar");
      }
      return;
    }

    print('INTENTANDO GUARDAR LOS DATOS');
    print('INFRACCIONESDATOS: $infraccionesDatos');

    String dominio = dominioController.text;
    String marca = marcaController.text;
    String modelo = modeloController.text;
    int cilindrada = int.tryParse(cilindradaController.text) ?? 0;

    String pkpersona_app = this.pkpersona_app;
    String pkmoto_app = this.pkmoto_app;
    String pkcontrol_moto = this.pkcontrol_moto;
    String fktipo_control = this.fktipo_control;

    String apellido = widget.apellido;
    String nombre = widget.nombre;
    int telefono = int.tryParse(widget.telefono) ?? 0;

    List<String> tipoControles = [];
    try {
      final controlList = await tipoControles;
      tipoControles = controlList.map((control) => control.toString()).toList();
    } catch (e) {
      print('Error fetching tipoControles: $e');
    }

    try {
      await cargarControlMoto(
        context,
        pkpersona_app,
        apellido,
        nombre,
        telefono,
        pkmoto_app,
        dominio,
        marca,
        modelo,
        cilindrada,
        latitud,
        longitud,
        1,
        tipoControles, // Pass the tipoControles list
      );

      await _guardarTipoControles();

      for (var data in infraccionesDatos) {
        await cargarFotoControlMoto(pkcontrol_moto, data);
      }

      if (mounted) {
        _mostrarMensaje("Guardado exitoso");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DNI(), // Ensure to import DniScreen
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        print('Error al guardar los datos: $e');
        _mostrarMensaje("Error al guardar los datos");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    final TextTheme texto = Theme.of(context).textTheme;
    final Size size = MediaQuery.of(context).size;
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: const Color(0xFF40A5DD),
      centerTitle: true,
      toolbarHeight: 150.0,
      title: Text(
        'LISTADO',
        style: size.width >= 400
            ? texto.headlineLarge!
                .copyWith(color: Colors.white, fontWeight: FontWeight.bold)
            : texto.headlineSmall!
                .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildInfraccionesList(),
            Divider(color: Colors.lightBlue),
            _buildDatosMoto(),
            Divider(color: Colors.lightBlue),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfraccionesList() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.4,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(items[index].name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _buildRadioButton(items[index], 'Sí', false, index),
                _buildRadioButton(items[index], 'No', true, index),
                SizedBox(width: 8),
                _buildCircleIndicator(items[index]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRadioButton(Item item, String label, bool value, [int? index]) {
    return Row(
      children: [
        Text(label),
        Radio<bool>(
          value: value,
          groupValue: item.isSelected,
          onChanged: (bool? value) {
            setState(() {
              item.isSelected = value;
              _seleccionInfracciones();
            });
          },
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildCircleIndicator(Item item) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: Color(0xFF40A5DD), // Light blue border color
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '${item.infracciones}', // Display 0 or 1
          style: TextStyle(
            color: Color(0xFF40A5DD), // Text color to match the border
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDatosMoto() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'DATOS DE LA MOTO',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.lightBlue),
            ),
            SizedBox(height: 16),
            _buildDominio(),
            SizedBox(height: 16),
            _buildTextField('MARCA:', marcaController),
            SizedBox(height: 16),
            _buildTextField('MODELO:', modeloController),
            SizedBox(height: 16),
            _buildTextField('CILINDRADA:', cilindradaController,
                isNumeric: true),
          ],
        ),
      ),
    );
  }

  Widget _buildDominio() {
    return Row(
      children: <Widget>[
        Expanded(
          child: _buildTextField('DOMINIO:', dominioController),
        ),
        SizedBox(width: 8),
        GestureDetector(
          onTap: () async {
            await _consultaDominio();
          },
          child: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
            ),
            child: Icon(
              Icons.search,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isNumeric = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label),
        TextField(
          controller: controller,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.camera_alt, color: Colors.blue),
            onPressed: () {
              _sacarFoto(0);
            },
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VerFotoListado(
                  pkcontrol_moto: pkcontrol_moto,
                  // TODO: modificar para enviar la lista de archivos
                  foto: infraccionesDatos,
                ),
              ),
            ),
            icon: Icon(
              Icons.photo,
              color: Colors
                  .blue, // Asegúrate de que el color sea el mismo que el de la cámara
            ),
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
            onPressed: () {
              _guardarDatos();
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
  bool? isSelected;
  int infracciones;

  Item({required this.name, this.isSelected, this.infracciones = 0});
}
