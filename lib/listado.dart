import 'dart:io'; // Importa para usar File

import 'package:cuidar_la_vida/verfotolistado.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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

  @override
  Widget build(BuildContext context) {
    var keyboardIsOpen = MediaQuery.of(context).viewInsets.bottom != 0.0;
    final texto = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF40A5DD),
        centerTitle: true,
        toolbarHeight: 150.0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Colors.white), // Icono de flecha hacia atrás
          onPressed: () {
            Navigator.pop(
                context); // Navega hacia atrás en la pila de navegación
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
      body: SingleChildScrollView(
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
                          value: true,
                          groupValue: items[index].isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              items[index].isSelected = value;
                            });
                          },
                        ),
                        SizedBox(
                            width:
                                8), // Espaciado entre el radio y el círculo de infracciones
                        Text('No'),
                        Radio<bool>(
                          value: false,
                          groupValue: items[index].isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              items[index].isSelected = value;
                            });
                          },
                        ),
                        SizedBox(
                            width: 8), // Espaciado entre el radio y el círculo
                        Container(
                          padding: EdgeInsets.all(8), // Espaciado interno
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white, // Color de fondo blanco
                            border: Border.all(
                              color:
                                  Color(0xFF40A5DD), // Color del borde celeste
                              width: 2, // Ancho del borde
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '${items[index].infracciones}', // Número de infracciones
                              style: TextStyle(
                                color: Color(
                                    0xFF40A5DD), // Color del texto celeste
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
            Divider(
              color: Colors.lightBlue,
            ),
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
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('MARCA:'),
                  TextField(
                    controller: marcaController,
                    decoration: InputDecoration(
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('MODELO:'),
                  TextField(
                    controller: modeloController,
                    decoration: InputDecoration(
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('CILINDRADA:'),
                  TextField(
                    controller: cilindradaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: UnderlineInputBorder(),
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
                    child:
                        Text('GUARDAR', style: TextStyle(color: Colors.white)),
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
    );
  }
}

class Item {
  String name;
  bool? isSelected;
  int infracciones;

  Item({required this.name, this.isSelected, this.infracciones = 0});
}
