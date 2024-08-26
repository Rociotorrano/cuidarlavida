import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'guardado.dart';
import 'ojo.dart';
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
  File? _image;
  String _pkpersona_app = '';
  String _pkmoto_app = '';
  String _latitud = '';
  String _longitud = '';

  File? get image => _image;
  String get pkpersona_app => _pkpersona_app;
  String get pkmoto_app => _pkmoto_app;
  String get latitud => _latitud;
  String get longitud => _longitud;

  void setImage(File image) {
    _image = image;
    notifyListeners();
  }

  void setDatos(String pkpersona_app, String pkmoto_app, String latitud,
      String longitud) {
    _pkpersona_app = pkpersona_app;
    _pkmoto_app = pkmoto_app;
    _latitud = latitud;
    _longitud = longitud;
    notifyListeners();
  }
}

class ListadoScreen extends StatefulWidget {
  @override
  _ListadoScreenState createState() => _ListadoScreenState();
}

class _ListadoScreenState extends State<ListadoScreen> {
  String pkpersona_app = '';
  String pkmoto_app = '';
  String latitud = '';
  String longitud = '';
  File? image;
  List<dynamic> infracciones = [];
  final String dni = '';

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

  String dominio = '', marca = '', modelo = '', cilindrada = '';
  String pkcontrol_moto = '';
  String fktipo_control = '';

  List<XFile>? _images = [];
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _cargarInfracciones();
  }

  Future<void> _cargarInfracciones() async {
    try {
      final List<dynamic> result = await traerControles(dni);
      setState(() {
        infracciones = result;
      });
    } catch (e) {
      print('Error al cargar infracciones: $e');
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedImage =
        await picker.pickImage(source: ImageSource.camera);
    if (pickedImage != null) {
      setState(() {
        _images ??= [];
        _images!.add(pickedImage);
        image = File(pickedImage.path);
      });
      Provider.of<ListadoData>(context as BuildContext, listen: false)
          .setImage(File(pickedImage.path));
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
    ScaffoldMessenger.of(context as BuildContext).showSnackBar(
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
          Navigator.pop(context as BuildContext);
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
      actions: [
        IconButton(
          icon: Icon(Icons.remove_red_eye, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context as BuildContext,
              MaterialPageRoute(
                builder: (context) => OjoScreen(
                  pkpersonaApp: '',
                ),
              ),
            );
          },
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
      height: MediaQuery.of(context as BuildContext).size.height * 0.4,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(items[index].name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _buildRadioButton(items[index], 'Sí', false),
                _buildRadioButton(items[index], 'No', true),
                _buildInfraccionesCount(items[index]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRadioButton(Item item, String label, bool value) {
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
            onPressed: _pickImage,
          ),
          IconButton(
            icon: Icon(Icons.image, color: Colors.blue),
            onPressed: () {
              Navigator.push(
                context as BuildContext,
                MaterialPageRoute(
                  builder: (context) => VerFotoListado(
                    imagenes:
                        _images!.map((xfile) => File(xfile.path)).toList(),
                    pkcontrol_moto: pkcontrol_moto,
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

              //GUARDA LA INFORMACION
              await cargarFotoControlMoto(pkcontrol_moto, image!);
              await cargarControlMoto(
                context as BuildContext,
                pkpersona_app.trim(),
                pkmoto_app.trim(),
                double.parse(latitud) as String,
                double.parse(longitud) as String,
                1,
              );
              await tipoControles(fktipo_control);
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
  bool? isSelected;
  int infracciones;

  Item({required this.name, this.isSelected, this.infracciones = 0});
}
