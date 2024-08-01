import 'dart:io';

import 'package:flutter/material.dart';

class VerFotoListado extends StatefulWidget {
  final List<File> imagenes;

  VerFotoListado({required this.imagenes});

  @override
  _VerFotoListadoState createState() => _VerFotoListadoState();
}

class _VerFotoListadoState extends State<VerFotoListado> {
  late List<File> fotos;

  @override
  void initState() {
    super.initState();
    fotos = List.from(widget.imagenes); // Copia la lista de imágenes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading:
            true, // Asegura que el ícono de retroceso sea visible
        backgroundColor: Colors.lightBlue, // Cambia el color de fondo a celeste
        iconTheme: IconThemeData(
          color:
              Colors.white, // Cambia el color del ícono de retroceso a blanco
        ),
      ),
      body: Container(
        color: Colors.white,
        child: ListView.builder(
          itemCount: fotos.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        insetPadding: EdgeInsets.all(10),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Image.file(fotos[index]),
                        ),
                      );
                    },
                  );
                },
                child: Image.file(fotos[index]),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  setState(() {
                    fotos.removeAt(index); // Elimina la imagen de la lista
                  });
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
