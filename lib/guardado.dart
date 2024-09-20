import 'dart:convert'; // Necesitarás esto para convertir a/from JSON
import 'dart:io';

import 'package:cuidar_la_vida/dni.dart';
import 'package:cuidar_la_vida/globals.dart';
import 'package:cuidar_la_vida/listado.dart';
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

//?TRAER DNI

Future<List<dynamic>> traerDni(String dni) async {
  var url = Uri.parse('https://backend.sim.lacosta.gob.ar/transporte/traerDni');
  //https://backend.sim.lacosta.gob.ar/transporte/traerDni
  //http://11.11.15.20:5011/

  try {
    if (dni.isNotEmpty) {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${globals.miTokenGlobal}',
        },
        body: jsonEncode({"dni": dni}),
      );

      if (response.statusCode == 200) {
        final dynamic result = jsonDecode(response.body);

        if (result is List && result.isNotEmpty) {
          return result;
        } else {
          print('No se encontró un dni válido');
          return [];
        }
      } else {
        print('Error en la respuesta del servidor: ${response.statusCode}');
        return [];
      }
    } else {
      print('El DNI está vacío');
      return [];
    }
  } catch (e) {
    print('Ocurrió un error: $e');
    return [];
  }
}

//?FUNCION PARA TRAER CONTROLES QUE LE HICIERON A LA MOTO (MENU)

Future<List<Map<String, dynamic>>> traerControles(String pkpersona_app) async {
  var url =
      Uri.parse('https://backend.sim.lacosta.gob.ar/transporte/traerControles');

  try {
    if (pkpersona_app.isNotEmpty) {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${globals.miTokenGlobal}',
        },
        body: jsonEncode({"pkpersona_app": pkpersona_app}),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result is List && result.isNotEmpty) {
          return List<Map<String, dynamic>>.from(result);
        } else {
          print('No se encontró un control valido');
          return [];
        }
      } else {
        print('Error en la respuesta del servidor: ${response.statusCode}');
        return [];
      }
    } else {
      print('El control MENU está vacío');
      return [];
    }
  } catch (e) {
    print('Ocurrió un error: $e');
    return [];
  }
}

//?TRAER LOS LOS DOMINIOS DE LAS MOTOS

Future<List<dynamic>> traerDominioMoto(String dominio) async {
  var url = Uri.parse(
      'https://backend.sim.lacosta.gob.ar/transporte/traerDominioMoto');

  try {
    if (dominio.isNotEmpty) {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${globals.miTokenGlobal}',
        },
        body: jsonEncode({"dominio": dominio}),
      );

      print('Dominio: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic result = jsonDecode(response.body);

        if (result is List && result.isNotEmpty) {
          return result;
        } else {
          print('No se encontró un dominio valido');
          return [];
        }
      } else {
        print('Error en la respuesta del servidor: ${response.statusCode}');
        return [];
      }
    } else {
      print('El dominio está vacío');
      return [];
    }
  } catch (e) {
    print('Ocurrió un error: $e');
    return [];
  }
}

//?TRAER LOS CONTROLES PARA MARCAR AL LADO DE LOS SI Y NO

Future<List<dynamic>> traerTipoControles() async {
  var url = Uri.parse(
      'https://backend.sim.lacosta.gob.ar/transporte/traerTipoControles');

  try {
    final response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
    );

    print('tipocontoles: ${response.body}');

    if (response.statusCode == 200) {
      final dynamic result = jsonDecode(response.body);

      if (result is List && result.isNotEmpty) {
        return result;
      } else {
        print('No se encontró un tipocontoles valido');
        return [];
      }
    } else {
      print('Error en la respuesta del servidor: ${response.statusCode}');
      return [];
    }
  } catch (e) {
    print('Ocurrió un error: $e');
    return [];
  }
}

//?GUARDAR LAS FOTOS

Future<void> cargarFotoControlMoto(
    String pkcontrol_moto, File imagePath) async {
  print('CARGANDO FOTOS');
  var url = Uri.parse(
      'https://backend.sim.lacosta.gob.ar/transporte/cargarFotoControlMoto');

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
      print('Datos DE FOTO guardados exitosamente.');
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

Future<void> cargarControlMoto(
    BuildContext context,
    String pkpersona_app,
    String apellido,
    String nombre,
    int telefono,
    String pkmoto_app,
    String dominio,
    String marca,
    String modelo,
    int cilindrada,
    String latitud,
    String longitud,
    int siguiente,
    List<Item> tipoControles,
    String pkcontrol_moto,
    List<File> imagePath) async {
  print('CARGA FINAL ARRANCA');
  var url = Uri.parse(
      'https://backend.sim.lacosta.gob.ar/transporte/CargarControlMoto');

  try {
    final tipoControlesJson =
        tipoControles.map((item) => item.toJson()).toList();
    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      })
      ..fields['pkcontrol_moto'] = pkcontrol_moto
      ..fields["pkpersona_app"] = pkpersona_app
      ..fields["apellido"] = apellido
      ..fields["nombre"] = nombre
      ..fields["telefono"] = telefono.toString()
      ..fields["pkmoto_app"] = pkmoto_app
      ..fields["dominio"] = dominio
      ..fields["marca"] = marca
      ..fields["modelo"] = modelo
      ..fields["cilindrada"] = cilindrada.toString()
      ..fields["latitud"] = latitud
      ..fields["longitud"] = longitud
      ..fields["tipoControles"] = tipoControlesJson.toString()
      ..files;
    // for (var image in imagePath) {
    //   request.add(await http.MultipartFile.fromPath('imagePath', image.path));
    // }

    print("AVEEEEEEEEEEEE $request");
    var response = await request.send();

    if (response.statusCode == 200) {
      print('DATOS FINAL GUARDADOS.');
    } else {
      print('DATOS FINAL TODO MAL.');
      throw Exception('Error al guardar');
    }
  } catch (error) {
    print('Error al intentar guardar datos FINAL: $error');
    throw Exception('Ocurrió un error, intente nuevamente.');
  }
}

// Future<void> cargarControlMoto(
//   BuildContext context,
//   String pkpersona_app,
//   String apellido,
//   String nombre,
//   int telefono,
//   String pkmoto_app,
//   String dominio,
//   String marca,
//   String modelo,
//   int cilindrada,
//   String latitud,
//   String longitud,
//   int siguiente,
//   List<Item> tipoControles,
// ) async {
//   var url = Uri.parse('http://11.11.15.20:5011/CargarControlMoto');
//   final tipoControlesJson = tipoControles.map((item) => item.toJson()).toList();
//   final jsonData = jsonEncode({
//     "pkpersona_app": pkpersona_app,
//     "apellido": apellido,
//     "nombre": nombre,
//     "telefono": telefono,
//     "pkmoto_app": pkmoto_app,
//     "dominio": dominio,
//     "marca": marca,
//     "modelo": modelo,
//     "cilindrada": cilindrada,
//     "latitud": latitud,
//     "longitud": longitud,
//     "tipoControles": tipoControlesJson,
//   });

//   print('Payload to be sent: $jsonData');

//   try {
//     var response = await http.post(
//       url,
//       headers: <String, String>{
//         'Content-Type': 'application/json; charset=UTF-8',
//         'Authorization':
//             'Bearer ${globals.miTokenGlobal}', // Ensure this token is valid
//       },
//       body: jsonData,
//     );

//     if (response.statusCode == 200) {
//       print('Datos CARGAR CONTROL MOTO guardados exitosamente.');

//       if (siguiente == 1) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => DNI()),
//         );
//       }
//     } else {
//       print(
//           'La respuesta es incorrecta. Código de estado: ${response.statusCode}');
//       print('Respuesta del servidor: ${response.body}');

//       // Try parsing the response body if it's JSON and contains an error message
//       try {
//         final data = jsonDecode(response.body);
//         _mostrarMensajeGuardar(
//             context, data['error'] ?? 'Error desconocido', 0);
//       } catch (e) {
//         _mostrarMensajeGuardar(
//             context, 'Error en la respuesta del servidor.', 0);
//       }
//     }
//   } catch (error) {
//     print('Error al intentar guardar datos: $error');
//     _mostrarMensajeGuardar(context, 'Ocurrio un error, intente nuevamente.', 0);
//   }
// }

//?GUARDA EL TIPO DE CONTROL QUE LE HICIERON A LA MOTO

Future<List<dynamic>> tipoControles(String fktipo_control) async {
  var url =
      Uri.parse('https://backend.sim.lacosta.gob.ar/transporte/tipoControles');

  try {
    if (fktipo_control.isNotEmpty) {
      print('Attempting to GET from $url with fktipo_control: $fktipo_control');

      // Add query parameter to the URL if needed
      var uri = Uri.parse('$url?fktipo_control=$fktipo_control');

      final response = await http.get(
        uri,
        headers: <String, String>{
          'Authorization':
              'Bearer ${globals.miTokenGlobal}', // Ensure this token is valid
        },
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic result = jsonDecode(response.body);
        if (result is List && result.isNotEmpty) {
          return result;
        } else {
          print('No se encontró un control válido');
          return [];
        }
      } else {
        print('Error en la respuesta del servidor: ${response.statusCode}');
        print('Respuesta del servidor: ${response.body}');
        return [];
      }
    } else {
      print('El tipo de control está vacío');
      return [];
    }
  } catch (e) {
    print('Ocurrió un error: $e');
    return [];
  }
}
