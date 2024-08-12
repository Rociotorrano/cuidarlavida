import 'dart:convert'; // Necesitarás esto para convertir a/from JSON
import 'dart:io';

import 'package:cuidar_la_vida/dni.dart';
import 'package:cuidar_la_vida/globals.dart';
import 'package:cuidar_la_vida/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'globals.dart' as globals;
import 'servicios.dart';

//? ACEPTAR
Future<void> _mostrarMensajeGuardar(
    BuildContext context, String mensaje, int siguiente) async {
  BuildContext? validContext = context;
  showDialog(
    context: validContext,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Guardado con Éxito'),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () {
              if (siguiente == 1) {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              } else if (siguiente == 2) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => DNI()),
                );
              } else if (siguiente == 0) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Aceptar'),
          ),
        ],
      );
    },
  );
}

//? ACEPTAR
Future<void> dialogAceptar(
    BuildContext context, String texto, int pasar) async {
  BuildContext? validContext = context;
  showDialog(
    context: validContext,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () {
              if (pasar == 1) {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              } else if (pasar == 2) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => DNI()),
                );
              } else if (pasar == 0) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Aceptar'),
          ),
        ],
      );
    },
  );
}

//?LOGIN

Future<List<Login>?> login(
    BuildContext context, String usuario, String password, int pasar) async {
  var url = Uri.parse('https://backend.sim.lacosta.gob.ar/loguear');

//http://11.11.15.8:4011/login//
  final hasPermission = await handleLocationPermission(context);
  if (!hasPermission) {
    dialogAceptar(context, "No hay acceso al la ubicacion", 0);

    return null;
  }

  try {
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
      body: jsonEncode({"usuario": usuario, "password": password}),
    );

    if (response.statusCode == 200) {
      print('Datos enviados exitosamente.');
      final data = jsonDecode(response.body);
      if (data['estado']) {
        miTokenGlobal = data['token']; // Asignar valor a la variable global
        print('token.');
        print(globals.miTokenGlobal);

        if (pasar == 1)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DNI()),
          );
        return null;
      } else {
        print('La respuesta es incorrecta.');
        dialogAceptar(context, data['error'], 0);
        return null;
      }
    } else {
      print('Falló con status: ${response.statusCode}');
      print('Razón: ${response.reasonPhrase}');
      print('Cuerpo de respuesta: ${response.body}');

      return null;
    }
  } catch (error) {
    print('Error al intentar iniciar sesión: $error');
    dialogAceptar(context, 'Ocurrio un error, intente nuevamente.', 0);
    return null;
  }
}

//?TRAER LOS DNI

Future<List> traerDni(String dni) async {
  var url = Uri.parse('http://11.11.15.8:5011/traerDni');

  try {
    if (dni != '') {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${globals.miTokenGlobal}',
        },
        body: jsonEncode({
          "dni": dni,
        }),
      );

      if (response.statusCode == 200) {
        final dynamic result = jsonDecode(response.body);

        if (result is List) {
          return result;
        } else if (result is Map) {
          print('Received a map:');
          result.forEach((key, value) {
            print('$key: $value');
          });
          return [];
        } else {
          print(
              'Error: Expected a list or a map but received a ${result.runtimeType}');
          return [];
        }
      } else {
        return [];
      }
    } else {
      return [];
    }
  } catch (e) {
    print('ocurrio un error: $e');
    return [];
  }
}

//?FUNCION PARA GUARDAR DATOS DE LA MOTO

Future<void> traerDominioMoto(BuildContext context, String dominio,
    Object marca, String modelo, String cilindrada, int siguiente) async {
  var url = Uri.parse('http://11.11.15.8:5011/traerDominioMoto');
  print('''
dominio: $dominio
marca:$marca
modelo:$modelo
cilindrada:$cilindrada
''');

  try {
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
      body: jsonEncode({
        "dominio": dominio,
        "marca": marca,
        "modelo": modelo,
        "cilindrada": cilindrada
      }),
    );

    if (response.statusCode == 200) {
      print('Datos guardados exitosamente.');

      if (siguiente == 1)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DNI()),
        );
      return null;
    } else {
      print('La respuesta es incorrecta.');
      var data;
      _mostrarMensajeGuardar(context, data['error'], 0);
      return null;
    }
  } catch (error) {
    print('Error al intentar guardar datos: $error');
    _mostrarMensajeGuardar(context, 'Ocurrio un error, intente nuevamente.', 0);
    return null;
  }
}

//?GUARDAR LAS FOTOS

Future<void> cargarFotoControlMoto(
    String pkcontrol_moto, File imagePath) async {
  var url = Uri.parse('http://11.11.15.8:5011/cargarFotoControlMoto');

  try {
    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      })
      ..fields['pkcontrol_moto'] = pkcontrol_moto
      ..files
          .add(await http.MultipartFile.fromPath('imagePath', imagePath.path));

    var response = await request.send();

    if (response.statusCode == 200) {
      print('Datos guardados exitosamente.');
    } else {
      print('La respuesta es incorrecta.');
      throw Exception('Error al guardar la imagen');
    }
  } catch (error) {
    print('Error al intentar guardar datos: $error');
    throw Exception('Ocurrió un error, intente nuevamente.');
  }
}

//?FUNCION PARA GUARDAR DATOS DE LA MULTA

Future<void> cargarControlMoto(BuildContext context, String pkpersona_app,
    String pkmoto_app, String latitud, String longitud, int siguiente) async {
  var url = Uri.parse('http://11.11.15.8:5011/cargarControlMoto');
  print('''
    pkpersona_app: $pkpersona_app
    pkmoto_app:$pkmoto_app
    latitud:$latitud
    longitud:$longitud
''');

  try {
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
      body: jsonEncode({
        "pkpersona_app": pkpersona_app,
        "pkmoto_app": pkmoto_app,
        "latitud": latitud,
        "longitud": longitud
      }),
    );

    if (response.statusCode == 200) {
      print('Datos guardados exitosamente.');

      if (siguiente == 1)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DNI()),
        );
      return null;
    } else {
      print('La respuesta es incorrecta.');
      var data;
      _mostrarMensajeGuardar(context, data['error'], 0);
      return null;
    }
  } catch (error) {
    print('Error al intentar guardar datos: $error');
    _mostrarMensajeGuardar(context, 'Ocurrio un error, intente nuevamente.', 0);
    return null;
  }
}

//?FUNCION PARA TRAER CONTROLES

Future<void> traerControles(
    BuildContext context, String pkpersona_app, int siguiente) async {
  var url = Uri.parse('http://11.11.15.8:5011/traerControles');
  print('''
pkpersona_app: $pkpersona_app

''');

  try {
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
      body: jsonEncode({
        "pkpersona_app": pkpersona_app,
      }),
    );

    if (response.statusCode == 200) {
      print('Datos guardados exitosamente.');

      if (siguiente == 1)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DNI()),
        );
      return null;
    } else {
      print('La respuesta es incorrecta.');
      var data;
      _mostrarMensajeGuardar(context, data['error'], 0);
      return null;
    }
  } catch (error) {
    print('Error al intentar guardar datos: $error');
    _mostrarMensajeGuardar(context, 'Ocurrio un error, intente nuevamente.', 0);
    return null;
  }
}
