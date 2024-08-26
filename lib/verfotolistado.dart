import 'dart:io';

import 'package:cuidar_la_vida/guardado.dart';
import 'package:flutter/material.dart';

void main() => runApp(VerFotoListado(imagenes: [], pkcontrol_moto: ''));

class VerFotoListado extends StatefulWidget {
  final List<File> imagenes;
  final String pkcontrol_moto;

  VerFotoListado({required this.imagenes, required this.pkcontrol_moto});

  @override
  _VerFotoListadoState createState() => _VerFotoListadoState();
}

class _VerFotoListadoState extends State<VerFotoListado> {
  bool _isCargando = false;
  @override
  Widget build(BuildContext context) {
    print('_verFotosListado pkcontrol_moto: ${widget.pkcontrol_moto}');
    return Scaffold(
      appBar: AppBar(
        title: Text('Fotos'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.cloud_upload_rounded, color: Colors.lightBlue),
            onPressed: () async {
              setState(() {
                _isCargando =
                    true; // Indicamos que comenzamos a cargar las fotos
              });
              for (var imagenes in widget.imagenes) {
                await cargarFotoControlMoto(widget.pkcontrol_moto, imagenes);
              }
              setState(() {
                _isCargando =
                    false; // Indicamos que hemos terminado de cargar las fotos
              });
              if (!_isCargando) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Guardado con Éxito")),
                );
              }
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: ListView.builder(
          itemCount: widget.imagenes.length,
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
                          child: Image.file(widget.imagenes[index]),
                        ),
                      );
                    },
                  );
                },
                child: Image.file(widget.imagenes[index]),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  setState(() {
                    widget.imagenes.removeAt(index);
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
