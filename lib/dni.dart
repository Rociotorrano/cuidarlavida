import 'dart:ffi';
import 'dart:io';

import 'package:cuidarlavida/guardado.dart';
import 'package:cuidarlavida/listado.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(DNI());
}

class DNI extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: DniScreen());
  }
}

class DniScreen extends StatefulWidget {
  @override
  _DniScreenState createState() => _DniScreenState();
}

class _DniScreenState extends State<DniScreen> {
  final TextEditingController dniController = TextEditingController();
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoController = TextEditingController();
  final TextEditingController edadController = TextEditingController();
  String? selectedGrupoEtario;
  final TextEditingController numeroController = TextEditingController();
  final TextEditingController pisoController = TextEditingController();
  final TextEditingController dptoController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();

  bool _mostrarOpciones2 = true;
  bool _mostrarBotones = false;
  bool _mostrarCampos = true;
  bool _camposEditables = false;
  bool _camposRequeridos = false;
  String? dni;
  String? pktipo_control;
  List<DniDatos> dniDatos = [];
  bool _dniValido = false;

  List<Map<String, dynamic>> localidades = [];
  List<Map<String, dynamic>> calles = [];
  List<dynamic> gruposEtareos = [];
  String? selectedLocalidadId;
  String? selectedCalleId;
  String? fklocalidad;
  String? fkcalle;

  Future<void> _cargarGruposEtareos() async {
    final resultado = await traerGruposEtareos();
    setState(() {
      gruposEtareos = resultado;
    });
  }

  Future<void> _cargarLocalidades() async {
    localidades = await traerLocalidad('');
    localidades.forEach((localidad) => print(localidad));
    setState(() {});
  }

  Future<void> _cargarCalles(String fklocalidad) async {
    final nuevasCalles = await traerCalle(fklocalidad);
    setState(() {
      calles = nuevasCalles;
      selectedCalleId = null;
    });
  }

  Future<void> _consultarDni() async {
    setState(() {
      nombreController.text = '';
      apellidoController.text = '';
      edadController.text = '';
      selectedGrupoEtario = null;
      numeroController.text = '';
      pisoController.text = '';
      dptoController.text = '';
      telefonoController.text = '';
      _camposEditables = false;
      _mostrarOpciones2 = false;
      _mostrarBotones = false;
      _mostrarCampos = true;
    });

    if (dniController.text.trim().isNotEmpty) {
      try {
        final dynamic resultado = await traerDni(dniController.text.trim());
        if (kDebugMode) {
          print('Resultado de la solicitud: $resultado');
        }

        if (resultado.isNotEmpty) {
          final datos = resultado.first as Map<String, dynamic>;

          // 1. Cargar las calles antes de cualquier `setState`
          if (datos['fklocalidad'] != null) {
            await _cargarCalles(datos['fklocalidad'].toString());
          }

          // 2. Ahora sí, actualizar todo el estado de la UI en un solo `setState`
          setState(() {
            if (datos.isNotEmpty) {
              dniDatos = [DniDatos.fromJson(datos)];
            }

            nombreController.text = datos['nombre']?.toString() ?? '';
            apellidoController.text = datos['apellido']?.toString() ?? '';
            edadController.text = datos['edad']?.toString() ?? '';
            selectedGrupoEtario = datos['fkgrupo_etareo']?.toString();
            // Validar si el valor traído existe en los grupos cargados (opcional, depende de la consistencia del backend)
            // if (selectedGrupoEtario != null && !gruposEtareos.any((g) => g['fkgrupo_etareo'].toString() == selectedGrupoEtario)) {
            //   selectedGrupoEtario = null;
            // }
            telefonoController.text = datos['telefono']?.toString() ?? '';
            numeroController.text = datos['numero']?.toString() ?? '';
            pisoController.text = datos['piso']?.toString() ?? '';
            dptoController.text = datos['dpto']?.toString() ?? '';

            selectedLocalidadId = datos['fklocalidad']?.toString();
            selectedCalleId = datos['fkcalle']?.toString();

            // Lógica para manejar 'SIN DATO'
            final isCalleValid = calles.any(
              (calle) => calle['pkcalle'].toString() == selectedCalleId,
            );

            if (!isCalleValid &&
                (selectedCalleId == '0' || selectedCalleId == 'SIN DATO')) {
              final calleSinDato = {
                'pkcalle': selectedCalleId,
                'calle': 'SIN DATO',
              };
              calles.insert(0, calleSinDato);
            }

            _camposEditables = false;
            _mostrarBotones = true;
            _mostrarOpciones2 = true;
            _camposRequeridos = false;
          });
        } else {
          setState(() {
            DniDatos nuevoDniDatos = DniDatos(
              infracciones: [],
              pktipo_control: '',
              dni: dniController.text,
              apellido: '',
              nombre: '',
              edad: '',
              fkgrupo_etareo: '',
              fklocalidad: '',
              fkcalle: '',
              numero: 0,
              piso: '',
              dpto: '',
              telefono: '',
              eliminado: false,
            );
            dniDatos = [nuevoDniDatos];
            nombreController.text = '';
            apellidoController.text = '';
            edadController.text = '';
            selectedGrupoEtario = null;
            telefonoController.text = '';
            numeroController.text = '';
            pisoController.text = '';
            dptoController.text = '';

            // Limpia los valores seleccionados
            selectedLocalidadId = null;
            selectedCalleId = null;

            _camposEditables = true;
            _mostrarBotones = true;
            _camposRequeridos = true;
            _mostrarMensajeGuardado(
              'No se encontró información, por favor ingrese los datos para continuar',
            );
          });
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error en la solicitud : $e');
        }
        _mostrarMensajeGuardado('Ocurrió un error al consultar el DNI.');
      }
    }
  }

  void _validarCampos() {
    setState(() {
      _camposRequeridos =
          dniController.text.trim().isEmpty ||
          apellidoController.text.trim().isEmpty ||
          nombreController.text.trim().isEmpty ||
          edadController.text.trim().isEmpty ||
          (selectedGrupoEtario == null || selectedGrupoEtario!.isEmpty) ||
          telefonoController.text.trim().isEmpty ||
          numeroController.text.trim().isEmpty ||
          pisoController.text.trim().isEmpty ||
          dptoController.text.trim().isEmpty;
    });
  }

  @override
  void initState() {
    super.initState();
    _cargarLocalidades(); // Agrega esta línea
    _cargarGruposEtareos();
    apellidoController.addListener(_validarCampos);
    nombreController.addListener(_validarCampos);
    edadController.addListener(_validarCampos);
    telefonoController.addListener(_validarCampos);
    numeroController.addListener(_validarCampos);
    pisoController.addListener(_validarCampos);
    dptoController.addListener(_validarCampos);
  }

  @override
  void dispose() {
    // Asegúrate de desechar los controladores
    dniController.dispose();
    nombreController.dispose();
    apellidoController.dispose();
    edadController.dispose();
    numeroController.dispose();
    pisoController.dispose();
    dptoController.dispose();
    telefonoController.dispose();
    super.dispose();
  }

  Future<void> _mostrarMensajeGuardado(String mensaje) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;
    // Actualizar la validez del DNI al construir el widget
    _dniValido = dniController.text.trim().isNotEmpty;
    _validarCampos();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        centerTitle: true,
        toolbarHeight: 90.0,
        title: Text(
          'DATOS',
          style: size.width >= 400
              ? texto.headlineLarge!.copyWith(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                )
              : texto.headlineSmall!.copyWith(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
        ),
        actions: [
          IconButton(
            onPressed: _confirmarSalida,
            icon: Icon(Icons.logout),
            color: Colors.blue,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _dniValido && !_camposRequeridos
            ? () {
                int? telefonoFinalito = int.tryParse(telefonoController.text);
                if (telefonoFinalito == null) {
                  return;
                }
                int? numeroFinalito = int.tryParse(numeroController.text);
                if (numeroFinalito == null) {
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ListadoScreen(
                      dniDatos: dniDatos,
                      dni: dniController.text,
                      nombre: nombreController.text,
                      apellido: apellidoController.text,
                      edad: int.tryParse(edadController.text) ?? 0,
                      fkgrupo_etareo: selectedGrupoEtario ?? '',
                      telefono: telefonoFinalito,
                      fklocalidad: selectedLocalidadId!,
                      fkcalle: selectedCalleId ?? '',
                      numero: numeroFinalito,
                      piso: pisoController.text,
                      dpto: dptoController.text,
                      cantidad: '',
                      fktipoControl: '',
                      pktipo_control: '',
                    ),
                  ),
                );
              }
            : null,
        backgroundColor: Color(0xFF40A5DD),
        child: Icon(Icons.arrow_forward, color: Colors.white),
      ),
    );
  }

  Future<void> _confirmarSalida() async {
    bool salir =
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Confirmar'),
              content: Text('¿Deseas salir de la aplicación?'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () {
                    exit(0);
                  },
                  child: Text('Salir'),
                ),
              ],
            );
          },
        ) ??
        false;
    if (salir) {
      exit(0);
    }
  }

  Widget _buildDropdown(
    String label,
    List<Map<String, dynamic>> items,
    String? selectedValue,
    Function(String?) onChanged,
    String Function(Map<String, dynamic>) displayName,
    String Function(Map<String, dynamic>) valueName, {
    bool? enabled,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.black)),
        DropdownButtonFormField<String>(
          value: selectedValue,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: valueName(item),
              child: Text(displayName(item)),
            );
          }).toList(),
          onChanged: (enabled ?? _camposEditables) ? onChanged : null,
          decoration: InputDecoration(
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.lightBlue),
            ),
          ),
          validator: (value) {
            if (_camposRequeridos && value == null) {
              return 'Este campo es requerido';
            }
            return null;
          },
        ),
        if (_camposRequeridos && selectedValue == null)
          Text(
            '(*requerido)',
            style: TextStyle(color: Colors.red, fontSize: 12),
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
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            SizedBox(height: 20),
            _buildDniField(),
            if (!_dniValido)
              Text('(*requerido)', style: TextStyle(color: Colors.red)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _consultarDni,
              child: Text('CONSULTAR', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            SizedBox(height: 20),
            if (_mostrarCampos) ...[
              _buildTextFieldWithRequired('APELLIDO:', apellidoController),
              SizedBox(height: 20),
              _buildTextFieldWithRequired('NOMBRE:', nombreController),
              SizedBox(height: 20),

              _buildTextFieldWithRequired('EDAD:', edadController),
              SizedBox(height: 20),
              _buildDropdown(
                'GRUPO ETARIO:',
                gruposEtareos.map((e) => e as Map<String, dynamic>).toList(),
                selectedGrupoEtario,
                (String? newValue) {
                  setState(() {
                    selectedGrupoEtario = newValue;
                  });
                },
                (item) => item['grupo_etareo']?.toString() ?? '',
                (item) => item['pkgrupo_etareo']?.toString() ?? '',
                enabled: true,
              ),
              SizedBox(height: 20),
              // --- Dropdown de Localidades ---
              _buildDropdown(
                'LOCALIDAD:',
                localidades,
                selectedLocalidadId,
                (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedLocalidadId = newValue;
                      _cargarCalles(
                        newValue,
                      ); // Carga las calles de la nueva localidad
                      fklocalidad =
                          newValue; // Actualiza la variable para la navegación
                    });
                  }
                },
                (item) => item['localidad'] as String,
                (item) => item['pklocalidad'].toString(),
              ),
              SizedBox(height: 20),
              // --- Dropdown de Calles ---
              if (selectedLocalidadId != null)
                _buildDropdown(
                  'CALLE:',
                  calles,
                  selectedCalleId,
                  (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        selectedCalleId = newValue;
                        fkcalle =
                            newValue; // Actualiza la variable para la navegación
                      });
                    }
                  },
                  (item) => item['calle'] as String,
                  (item) => item['pkcalle'].toString(),
                ),
              SizedBox(height: 20),
              _buildTextFieldWithRequired('NÚMERO:', numeroController),
              SizedBox(height: 20),
              _buildTextFieldWithRequired('PISO:', pisoController),
              SizedBox(height: 20),
              _buildTextFieldWithRequired('DEPARTAMENTO:', dptoController),
              SizedBox(height: 20),
              _buildTextFieldWithRequired(
                'TELEFONO:',
                telefonoController,
                isTelefono: true,
              ),
            ],
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDniField() {
    return TextField(
      controller: dniController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'INGRESAR DNI',
        labelStyle: TextStyle(color: Colors.black),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isTelefono = false,
    required bool required,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: TextStyle(color: Colors.black)),
        TextField(
          controller: controller,
          keyboardType: isTelefono
              ? TextInputType
                    .phone // Cambiar a TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            border: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.lightBlue,
              ), // Cambiar a celeste
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextFieldWithRequired(
    String label,
    TextEditingController controller, {
    bool isTelefono = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          label,
          controller,
          isTelefono: isTelefono,
          required: _camposRequeridos,
        ),
        if (_camposRequeridos) // Mostrar mensaje si el campo es requerido
          Text(
            '(*requerido)',
            style: TextStyle(
              color: Colors.red,
              fontSize: 12,
            ), // Tamaño más pequeño
          ),
      ],
    );
  }
}

class Infraccion {
  final int cantidad;
  final int fktipo_control;

  Infraccion({required this.cantidad, required this.fktipo_control});

  factory Infraccion.fromJson(Map<String, dynamic> json) {
    return Infraccion(
      cantidad: json['cantidad'] ?? 0,
      fktipo_control: json['fktipo_control'] ?? 0,
    );
  }
}

class DniDatos {
  final List<Infraccion> infracciones;
  String pktipo_control;
  String dni;
  final String apellido;
  final String nombre;
  final String edad;
  final String fkgrupo_etareo;
  final String fklocalidad;
  final String fkcalle;
  int numero;
  final String piso;
  final String dpto;
  String telefono;

  final bool eliminado;

  DniDatos({
    required this.infracciones,
    required this.pktipo_control,
    required this.dni,
    required this.apellido,
    required this.nombre,
    required this.edad,
    required this.fkgrupo_etareo,
    required this.fklocalidad,
    required this.fkcalle,
    required this.numero,
    required this.piso,
    required this.dpto,
    required this.telefono,
    required this.eliminado,
  });

  factory DniDatos.fromJson(Map<String, dynamic> json) {
    var infraccionesJson = json['infracciones'] as List<dynamic>;
    List<Infraccion> infraccionesList = infraccionesJson
        .map((i) => Infraccion.fromJson(i as Map<String, dynamic>))
        .toList();

    return DniDatos(
      infracciones: infraccionesList,
      pktipo_control: json['pktipo_control'].toString(),
      dni: json['dni'].toString(),
      apellido: json['apellido'].toString(),
      nombre: json['nombre'].toString(),
      edad: json['edad'].toString(),
      fkgrupo_etareo: json['fkgrupo_etareo']?.toString() ?? '',
      fklocalidad: json['fklocalidad'].toString(),
      fkcalle: json['fkcalle'].toString(),
      numero: json['numero']?.toInt() ?? 0,
      piso: json['piso'].toString(),
      dpto: json['dpto'].toString(),
      telefono: json['telefono'].toString(),
      eliminado: json['eliminado'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'infracciones': infracciones,
      'pktipo_control': pktipo_control,
      'dni': dni,
      'apellido': apellido,
      'nombre': nombre,
      'edad': edad,
      'fkgrupo_etareo': fkgrupo_etareo,
      'fklocalidad': fklocalidad,
      'fkcalle': fkcalle,
      'numero': numero,
      'piso': piso,
      'dpto': dpto,
      'telefono': telefono,
      'eliminado': eliminado,
    };
  }
}
