import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'verfotolistado.dart';

void main() {
  runApp(ListadoApp());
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

class ListadoScreen extends StatefulWidget {
  @override
  _ListadoScreenState createState() => _ListadoScreenState();
}

class _ListadoScreenState extends State<ListadoScreen> {
  final List<Item> items = [
    Item(name: 'Casco', isSelected: null),
    Item(name: 'Registro', isSelected: null),
    Item(name: 'Seguro', isSelected: null),
    Item(name: 'Licencia', isSelected: null),
  ];

  final TextEditingController dominioController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController cilindradaController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  List<File> _imagenes = [];

  Future<void> _sacarfoto() async {
    final XFile? pickedImage =
        await _picker.pickImage(source: ImageSource.camera);

    if (pickedImage != null) {
      setState(() {
        _imagenes.add(File(pickedImage.path)); // Añade la imagen a la lista
      });
    }
  }

  //  para los si y no
  void _seleccionInfracciones() {
    for (var item in items) {
      item.infracciones = item.isSelected == true ? 1 : 0;
    }
    setState(() {});
  }

  void _mostrarDetalles(String nombre) {
    String fecha = '2024-08-05';
    String lugar = 'Buenos Aires';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Detalles de $nombre'),
          content: Text('Fecha: $fecha\nLugar: $lugar'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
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
      ),
      body: Container(
        color: Colors.white,
        width: double.infinity,
        height: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                height: MediaQuery.of(context).size.height * 0.4,
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(items[index].name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text('Sí'),
                          Radio<bool>(
                            value: false,
                            groupValue: items[index].isSelected,
                            onChanged: (bool? value) {
                              setState(() {
                                items[index].isSelected = value;
                                _seleccionInfracciones();
                              });
                            },
                          ),
                          SizedBox(width: 8),
                          Text('No'),
                          Radio<bool>(
                            value: true,
                            groupValue: items[index].isSelected,
                            onChanged: (bool? value) {
                              setState(() {
                                items[index].isSelected = value;
                                _seleccionInfracciones();
                              });
                            },
                          ),
                          SizedBox(width: 8),
                          IconButton(
                            icon:
                                Icon(Icons.remove_red_eye, color: Colors.blue),
                            onPressed: () {
                              _mostrarDetalles(items[index].name);
                            },
                          ),
                          SizedBox(width: 8),
                          Container(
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
                                '${items[index].infracciones}',
                                style: TextStyle(
                                  color: Color(0xFF40A5DD),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Divider(color: Colors.lightBlue),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'DATOS DE LA MOTO',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.lightBlue),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('DOMINIO:'),
                    TextField(
                      controller: dominioController,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text('MARCA:'),
                    TextField(
                      controller: marcaController,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text('MODELO:'),
                    TextField(
                      controller: modeloController,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text('CILINDRADA:'),
                    TextField(
                      controller: cilindradaController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.black),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
              Divider(color: Colors.lightBlue),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    IconButton(
                      icon: Icon(Icons.camera_alt, color: Colors.blue),
                      onPressed: _sacarfoto,
                    ),
                    IconButton(
                      icon: Icon(Icons.image, color: Colors.blue),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                VerFotoListado(imagenes: _imagenes),
                          ),
                        );
                      },
                    ),
                    Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        // Acción para el botón de Guardar
                      },
                      child: Text('GUARDAR',
                          style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
