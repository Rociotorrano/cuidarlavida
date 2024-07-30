import 'package:flutter/material.dart';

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
  // Lista de ítems para el checklist
  final List<Item> items = [
    Item(name: 'Casco', isSelected: null),
    Item(name: 'Registro', isSelected: null),
    Item(name: 'Seguro', isSelected: null),
    Item(name: 'Licencia', isSelected: null),
  ];

  // Controladores para los campos de texto
  final TextEditingController dominioController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController cilindradaController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Listado'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              height: MediaQuery.of(context).size.height *
                  0.6, // Ajusta el tamaño según sea necesario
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
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'DATOS DE LA MOTO',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Dominio:'),
                  TextField(
                    controller: dominioController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Ingrese el Dominio',
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('Marca:'),
                  TextField(
                    controller: marcaController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Ingrese la Marca',
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('Modelo:'),
                  TextField(
                    controller: modeloController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Ingrese el Modelo',
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('Cilindrada:'),
                  TextField(
                    controller: cilindradaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Ingrese la Cilindrada',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => MotosScreen()),
          // );
        },
        backgroundColor: Colors.lightBlue,
        child: Icon(Icons.add),
      ),
    );
  }
}

class Item {
  String name;
  bool? isSelected;

  Item({required this.name, this.isSelected});
}
