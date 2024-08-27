import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'guardado.dart';
import 'verfotolistado.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ListadoData(),
      child: ListadoApp(),
    ),
  );
}

class ListadoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ListadoScreen(),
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
  File? image;
  List<dynamic> infraccionesDatos = [];
  final TextEditingController dominioController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController cilindradaController = TextEditingController();
  bool _mostrarCampos = false;
  bool _camposEditables = true;

  final List<Item> items = [
    Item(name: 'Casco'),
    Item(name: 'Registro'),
    Item(name: 'Seguro'),
    Item(name: 'Licencia'),
  ];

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
    }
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
        if (infraccionesDatos[index]['fotos'] == null) {
          infraccionesDatos[index]['fotos'] = <File>[];
        }
        infraccionesDatos[index]['fotos'].add(file);
      });
    }
  }

  Future<void> _guardarDatos() async {
    if (infraccionesDatos.isNotEmpty) {
      // Aquí guardas la información y las fotos
      for (var data in infraccionesDatos) {
        await cargarFotoControlMoto(pkcontrol_moto, data['fotos']);
        await cargarControlMoto(
          context,
          pkpersona_app.trim(),
          pkmoto_app.trim(),
          latitud.toString(),
          longitud.toString(),
          1,
        );
        await tipoControles(fktipo_control);
      }
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: _buildAppBar(texto, size),
      body: _buildBody(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerFotoListado(
              pkcontrol_moto: pkcontrol_moto, // Pass the required parameters
              fotos: infraccionesDatos[]['fotos'] ?? [],
            ),
          ),
        ),
        child: Icon(Icons.photo_library),
      ),
    );
  }

  AppBar _buildAppBar(TextTheme texto, Size size) {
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
              IconButton(
                icon: Icon(Icons.camera_alt, color: Colors.blue),
                onPressed: () {
                  _sacarFoto(index);
                },
              ),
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

  Widget _buildInfraccionesCount(Item item) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: Color(0xFF40A5DD),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '${item.infracciones}',
          style: TextStyle(
            color: Color(0xFF40A5DD),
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
            _buildDominioField(),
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

  Widget _buildDominioField() {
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
              // El index aquí debe ser el correcto para agregar fotos a la lista correcta
              _sacarFoto(0); // Ajusta el índice según sea necesario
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
              await _guardarDatos();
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
