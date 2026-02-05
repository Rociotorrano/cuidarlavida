import 'dart:convert'; // Necesitarás esto para convertir a/from JSON

import 'dart:io';

import 'package:cuidarlavida/dni.dart';
import 'package:cuidarlavida/globals.dart';
import 'package:cuidarlavida/listado.dart';
import 'package:cuidarlavida/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'globals.dart' as globals;
import 'servicios.dart';

//? ACEPTAR
Future<void> _mostrarMensajeGuardar(
  BuildContext context,
  String mensaje,
  int siguiente,
) async {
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
  BuildContext context,
  String texto,
  int pasar,
) async {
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
  BuildContext context,
  String usuario,
  String password,
  int pasar,
) async {
  var url = Uri.parse('https://backend.sim.lacosta.gob.ar/loguear');

  final hasPermission = await handleLocationPermission(context);
  if (!hasPermission) {
    dialogAceptar(
      context,
      "No hay acceso a la ubicacion por favor habilite los servicios",
      0,
    );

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

Future<List<dynamic>> traerTipoControles() async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerTipoControles',
  );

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

Future<List<dynamic>> traerDominioMoto(String dominio) async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerDominioMoto',
  );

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

Future<List<dynamic>> traerTiposVehiculos() async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerTiposVehiculos',
  );

  try {
    final response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
    );

    print('traerTiposVehiculos: ${response.body}');

    if (response.statusCode == 200) {
      if (response.body.isNotEmpty) {
        final List<dynamic> resultado = json.decode(response.body);
        print("Respuesta de traerTiposVehiculos: $resultado");
        return resultado;
      } else {
        // Si el cuerpo está vacío, devuelve una lista vacía.
        print("Respuesta del backend está vacía, no hay tipos de vehículos.");
        return [];
      }
    } else {
      // Maneja errores de servidor (por ejemplo, 404, 500).
      print("Error del servidor: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    // Captura cualquier otro error, como un problema de conexión.
    print("Ocurrió un error en traerTiposVehiculos: $e");
    return [];
  }
}

Future<void> cargarFotoControlMoto(
  String pkcontrol_moto,
  File imagePath,
) async {
  print('CARGANDO FOTOS');
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/cargarFotoControlMoto',
  );

  try {
    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      })
      ..fields['pkcontrol_moto'] = pkcontrol_moto
      ..files.add(
        await http.MultipartFile.fromPath('imagePath', imagePath.path),
      );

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

Future<List<dynamic>> traerGruposEtareos() async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerGruposEtareos',
  );

  try {
    final response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
    );

    print('traerGruposEtareos: ${response.body}');

    if (response.statusCode == 200) {
      if (response.body.isNotEmpty) {
        final List<dynamic> resultado = json.decode(response.body);
        print("Respuesta de traerGruposEtareos: $resultado");
        return resultado;
      } else {
        print("Respuesta del backend está vacía, no hay grupos etarios.");
        return [];
      }
    } else {
      print("Error del servidor: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    print("Ocurrió un error en traerGruposEtareos: $e");
    return [];
  }
}

Future<List<dynamic>> traerSubcontrolesCasco() async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerSubcontrolesCasco',
  );
  try {
    final response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Error traerSubcontrolesCasco: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    print("Error en traerSubcontrolesCasco: $e");
    return [];
  }
}

Future<List<dynamic>> traerControlesCinturon() async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerControlesCinturon',
  );
  try {
    final response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Error traerControlesCinturon: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    print("Error en traerControlesCinturon: $e");
    return [];
  }
}

Future<List<dynamic>> traerControlesCelular() async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerControlesCelular',
  );
  try {
    final response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print("Error traerControlesCelular: ${response.statusCode}");
      return [];
    }
  } catch (e) {
    print("Error en traerControlesCelular: $e");
    return [];
  }
}

//?FUNCION PARA GUARDAR DATOS DE LA MULTA

Future<void> cargarControlMoto(
  BuildContext context,
  String dni,
  String pkpersona_app,
  String apellido,
  String nombre,
  int? edad,
  String fkgrupo_etareo,
  String fklocalidad,
  String fkcalle,
  int? numero,
  String piso,
  String dpto,
  int? telefono,
  String pkmoto_app,
  int pktipo_vehiculo,
  String dominio,
  String marca,
  String modelo,
  String cilindrada,
  String latitud,
  String longitud,
  int siguiente,
  List<Item> tipoControles,
  String pkcontrol_moto,
  List<File> imagePath,
  List<Map<String, dynamic>> controlesEspecificos,
) async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/cargarControlMoto',
  );

  try {
    final tipoControlesJson = tipoControles
        .map((item) => item.toJson())
        .toList();
    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      })
      ..fields["dni"] = dni
      ..fields["pkpersona_app"] = pkpersona_app
      ..fields["apellido"] = apellido
      ..fields["nombre"] = nombre
      ..fields["edad"] = edad.toString()
      ..fields["fkgrupo_etareo"] = fkgrupo_etareo
      ..fields["fklocalidad"] = fklocalidad
      ..fields["fkcalle"] = fkcalle
      ..fields["numero"] = numero.toString()
      ..fields["piso"] = piso
      ..fields["dpto"] = dpto
      ..fields["telefono"] = telefono.toString()
      ..fields["pkmoto_app"] = pkmoto_app
      ..fields["pktipo_vehiculo"] = pktipo_vehiculo.toString()
      ..fields["dominio"] = dominio
      ..fields["marca"] = marca
      ..fields["modelo"] = modelo
      ..fields["cilindrada"] = cilindrada
      ..fields["latitud"] = latitud
      ..fields["longitud"] = longitud
      ..fields["tipoControles"] = jsonEncode(tipoControlesJson)
      ..fields["controlesEspecificos"] = jsonEncode(controlesEspecificos)
      ..fields['pkcontrol_moto'] = pkcontrol_moto
      ..files;

    for (var image in imagePath) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'imagePath', // este nombre debe coincidir con el backend
          image.path,
        ),
      );
    }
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

//? TRAER LOCALIDADES
Future<List<Map<String, dynamic>>> traerLocalidad(localidades) async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/generales/localidades',
  );

  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
      body: jsonEncode({"localidades": localidades}),
    );

    if (response.statusCode == 200) {
      final dynamic jsonBody = json.decode(response.body);

      if (jsonBody is Map &&
          jsonBody.containsKey('data') &&
          jsonBody['data'] is List) {
        return List<Map<String, dynamic>>.from(jsonBody['data']);
      } else if (jsonBody is List) {
        return List<Map<String, dynamic>>.from(jsonBody);
      } else {
        throw Exception('Formato de respuesta inesperado.');
      }
    } else {
      throw Exception('Error en la solicitud: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error al obtener localidades: $e');
  }
}

//? TRAER CALLES
Future<List<Map<String, dynamic>>> traerCalle(fklocalidad) async {
  var url = Uri.parse('https://backend.sim.lacosta.gob.ar/generales/calles');

  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${globals.miTokenGlobal}',
      },
      body: jsonEncode({"fklocalidad": fklocalidad}),
    );

    if (response.statusCode == 200) {
      final dynamic jsonBody = json.decode(response.body);

      if (jsonBody is Map &&
          jsonBody.containsKey('data') &&
          jsonBody['data'] is List) {
        return List<Map<String, dynamic>>.from(jsonBody['data']);
      } else if (jsonBody is List) {
        return List<Map<String, dynamic>>.from(jsonBody);
      } else {
        throw Exception('Formato de respuesta inesperado.');
      }
    } else {
      throw Exception('Error en la solicitud: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error al obtener calles: $e');
  }
}

//?PARA LA PESTAÑA DE OJO NADA MAS
Future<List<Map<String, dynamic>>> traerControles(String pkpersona_app) async {
  var url = Uri.parse(
    'https://backend.sim.lacosta.gob.ar/transporte/traerControles',
  );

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
