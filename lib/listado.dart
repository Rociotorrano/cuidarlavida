import 'dart:io';

import 'package:cuidar_la_vida/dni.dart';
import 'package:cuidar_la_vida/verfotolistado.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'guardado.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ListadoData(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Listado App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: ListadoScreen(
        dniDatos: [],
        dni: '',
        nombre: '',
        apellido: '',
        fklocalidad: '',
        fkcalle: '',
        numero: 0,
        piso: '',
        dpto: '',
        telefono: 0,
        fktipoControl: '',
        cantidad: '',
        pktipo_control: '',
      ),
    );
  }
}

class ListadoData extends ChangeNotifier {
  File? _foto;
  String pktipo_control = '';
  String _pkmoto_app = '';
  String _latitud = '';
  String _longitud = '';

  File? get foto => _foto;

  String get pkmoto_app => _pkmoto_app;
  String get latitud => _latitud;
  String get longitud => _longitud;

  void setDatos(String pktipo_control, String pkmoto_app, String latitud,
      String longitud, String foto) {
    pktipo_control = pktipo_control;
    _pkmoto_app = pkmoto_app;
    _latitud = latitud;
    _longitud = longitud;
    _foto = File(foto);
    notifyListeners();
  }

  void setFoto(File foto) {
    _foto = foto;
    notifyListeners();
  }
}

class ListadoScreen extends StatefulWidget {
  final List<DniDatos> dniDatos;
  final String dni;
  final String nombre;
  final String apellido;

  final String fklocalidad;
  final String fkcalle;
  final int? numero;
  final String piso;
  final String dpto;
  final int? telefono;
  final String fktipoControl;
  final String cantidad;
  final String pktipo_control;

  ListadoScreen({
    required this.dniDatos,
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.fklocalidad,
    required this.fkcalle,
    required this.numero,
    required this.piso,
    required this.dpto,
    required this.telefono,
    required this.cantidad,
    required this.fktipoControl,
    required this.pktipo_control,
  });

  @override
  _ListadoScreenState createState() => _ListadoScreenState();
}

class _ListadoScreenState extends State<ListadoScreen> {
  String pkcontrol_moto = '';
  String fktipo_control = '';

  String latitud = '';
  String longitud = '';
  String dni = '';
  String pktipo_control = '';
  String apellido = '';
  String nombre = '';
  String fklocalidad = '';
  String fkcalle = '';
  int? numero = 0;
  String piso = '';
  String dpto = '';
  int? telefono = 0;
  String pkmoto_app = '';

  File? image;
  List<File> infraccionesDatos = [];
  List<Item> tipoControlesList = [];
  final TextEditingController dominioController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController cilindradaController = TextEditingController();
  bool _dominioValido = false;
  bool _camposRequeridos = false;
  bool _marcaRequerida = false;
  bool _modeloRequerido = false;
  bool _cilindradaRequerida = false;

  String _selectedTipoVehiculo = '';
  List<dynamic> _tiposVehiculoList = [];
  int pktipo_vehiculo = 0;

  Future<void> _traerTiposVehiculos() async {
    try {
      final List<dynamic> resultado = await traerTiposVehiculos();
      if (mounted) {
        setState(() {
          _tiposVehiculoList = resultado;
          // Selecciona el primer elemento por defecto si la lista no está vacía
          if (_tiposVehiculoList.isNotEmpty) {
            _selectedTipoVehiculo = _tiposVehiculoList[0]['tipo_vehiculo'];
            pktipo_vehiculo = _tiposVehiculoList[0]['pktipo_vehiculo'];
          }
        });
      }
    } catch (e) {
      print('Error al traer los tipos de vehículos: $e');
      _mostrarMensajeGuardado('Error al cargar tipos de vehículos');
    }
  }

  @override
  void initState() {
    super.initState();
    final datitosRealesDni =
        widget.dniDatos.map((item) => item.toJson()).toList();

    pktipo_control = (datitosRealesDni.isNotEmpty
            ? datitosRealesDni[0]['pktipo_control']
            : 0)
        .toString();
    pkmoto_app =
        (datitosRealesDni.isNotEmpty ? datitosRealesDni[0]['pkmoto_app'] : 0)
            .toString();
    latitud =
        (datitosRealesDni.isNotEmpty ? datitosRealesDni[0]['latitud'] : '')
            .toString(); //poner la latitud y longitud del token
    longitud =
        (datitosRealesDni.isNotEmpty ? datitosRealesDni[0]['longitud'] : '')
            .toString();
    dni = (datitosRealesDni.isNotEmpty ? datitosRealesDni[0]['dni'] : '')
        .toString();
    _traerTiposVehiculos();

    // Use the data passed from DniScreen
    apellido = widget.apellido;
    nombre = widget.nombre;
    fklocalidad = widget.fklocalidad;
    fkcalle = widget.fkcalle;
    numero = widget.numero;
    piso = widget.piso;
    dpto = widget.dpto;
    telefono = widget.telefono;
    fktipo_control = widget.fktipoControl;

    print("DNIIIIIIIIIII $dni");
    traerControlesCasco();
  }

  Future<void> _consultaDominio() async {
    try {
      final List<dynamic> resultado =
          await traerDominioMoto(dominioController.text);

      print('Resultado de la consulta: $resultado');

      if (resultado.isNotEmpty) {
        setState(() {
          pkmoto_app = resultado[0]["pkmoto_app"].toString();
          marcaController.text = resultado[0]["marca"] ?? "";
          modeloController.text = resultado[0]["modelo"] ?? "";
          cilindradaController.text = resultado[0]["cilindrada"] ?? "";
          _camposRequeridos =
              false; // No son requeridos si se encontró información
        });
      } else {
        setState(() {
          marcaController.clear();
          modeloController.clear();
          cilindradaController.clear();
          _camposRequeridos = true; // Marcar campos como requeridos
          _mostrarMensajeGuardado(
              'No se encontró información, por favor ingrese los datos para continuar');
        });
      }
    } catch (e) {
      print('Error en la solicitud: $e');
    }
  }

  Future<void> traerControlesCasco() async {
    try {
      // Define pkpersona_app with the correct value before using it
      final String pkpersona_app = dni; // or assign the appropriate value
      final List<dynamic> resultado = await traerTipoControles();
      print('Resultado de la consulta: $resultado');

      if (resultado.isNotEmpty) {
        setState(() {
          // Primero, crea un mapa para contar las infracciones por tipo de control.
          Map<int, int> infraccionesCountMap = {};
          if (widget.dniDatos.isNotEmpty) {
            for (var infraccion in widget.dniDatos[0].infracciones) {
              int tipoControl = infraccion.fktipo_control;
              int cantidad = infraccion.cantidad;

              if (infraccionesCountMap.containsKey(tipoControl)) {
                infraccionesCountMap[tipoControl] =
                    (infraccionesCountMap[tipoControl] ?? 0) + cantidad;
              } else {
                infraccionesCountMap[tipoControl] = cantidad;
              }
            }
          }

          // Luego, mapea `resultado` a `tipoControlesList`, actualizando `infracciones` según el mapa.
          tipoControlesList = resultado.map((item) {
            int tipoControl = item['pktipo_control'] ?? 0;
            int infraccionesCount = infraccionesCountMap[tipoControl] ?? 0;

            return Item(
                name: item['control'] ?? '', // Usar 'control' aquí
                isSelected: true,
                infracciones: infraccionesCount,
                pktipo_control: item['pktipo_control']);
          }).toList();
        });
      } else {
        setState(() {
          tipoControlesList.clear();
          _mostrarMensajeGuardado('No se encontró información');
        });
      }
    } catch (e) {
      print('Error en la solicitud: $e');
    }
  }

  Future<void> _mostrarMensajeGuardado(String mensaje) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _sacarFoto(int index) async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      File file = File(image.path);
      setState(() {
        infraccionesDatos.add(file);
      });
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _guardartipoControl() async {
    if (tipoControlesList.isEmpty) {
      print('La lista de tipoControlesList está vacía.');
      return;
    }

    // Filter items where `infracciones == 0` (which means "No" is selected)
    List<Item> itemsMarcadosSi =
        tipoControlesList.where((item) => item.infracciones == 0).toList();

    if (itemsMarcadosSi.isEmpty) {
      print('No hay infracciones marcadas con "No" para guardar.');
      return;
    }

    // Proceed to save only the items marked with "No"
    for (var item in itemsMarcadosSi) {
      try {
        // Here you could call the save function
        print('Tipo de control guardado para: ${item.name}');
      } catch (e) {
        print('Error al guardar tipo de control (${item.name}): $e');
      }
    }
  }

  Future<void> _guardarDatos() async {
    try {
      if (infraccionesDatos.isEmpty) {
        if (mounted) {
          _mostrarMensaje("Por favor, primero tome una foto antes de guardar");
        }
        return;
      }

      List<Item> itemsMarcadosSi =
          tipoControlesList.where((item) => item.isSelected == false).toList();

      if (itemsMarcadosSi.isEmpty) {
        print('No hay infracciones marcadas con "Si" para guardar.');
        _mostrarMensaje(
            "Por favor, marque una o más infracciones antes de guardar.");
        return;
      }

      final tipoControlesJson =
          itemsMarcadosSi.map((item) => item.toJson()).toList();

      print('INTENTANDO GUARDAR LOS DATOS');
      print('INFRACCIONESDATOS: $infraccionesDatos');
      print('INFRACCIONESDATOS: $this.pktipo_control');
      print('INFRACCIONESDATOS: $this.dni');
      print('INFRACCIONESDATOS: $this.pkcontrol_moto');

      String dominio = dominioController.text;
      String marca = marcaController.text;
      String modelo = modeloController.text;
      String cilindrada = cilindradaController.text;

      String dni = this.dni;
      String? pktipo_control = this.pktipo_control;
      String? pkmoto_app = this.pkmoto_app;
      String pkcontrol_moto = this.pkcontrol_moto;
      String fktipo_control = this.fktipo_control;

      String apellido = widget.apellido;
      String nombre = widget.nombre;
      String fklocalidad = widget.fklocalidad;
      String fkcalle = widget.fktipoControl;
      int? numero = widget.numero;
      String piso = widget.piso;
      String dpto = widget.dpto;
      int? telefono = widget.telefono;

      print('dni: $dni');
      print('pktipo_control: $pktipo_control');

      print('apellido: $apellido');
      print('nombre: $nombre');
      print('fklocalidad: $fklocalidad');
      print('fkcalle: $fkcalle');
      print('numero: $numero');
      print('piso: $piso');
      print('dpto: $dpto');

      print('telefono: $telefono');

      print('pkmoto_app: $pkmoto_app');
      print('dominio: $dominio');
      print('pktipo_vehiculo: $pktipo_vehiculo');
      print('marca: $marca');
      print('modelo: $modelo');
      print('cilindrada: $cilindrada');
      print('latitud: $latitud');
      print('longitud: $longitud');
      print('itemsMarcadosSi: $itemsMarcadosSi');
      print('pkcontrol_moto: $pkcontrol_moto');
      print('infraccionesDatos: $infraccionesDatos');

      await cargarControlMoto(
        context,
        dni,
        pktipo_control,
        apellido,
        nombre,
        fklocalidad,
        fkcalle,
        numero,
        piso,
        dpto,
        telefono,
        pkmoto_app,
        pktipo_vehiculo,
        dominio,
        marca,
        modelo,
        cilindrada,
        latitud,
        longitud,
        1,
        itemsMarcadosSi,
        pkcontrol_moto,
        infraccionesDatos,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Datos guardados con éxito'),
            duration: const Duration(seconds: 2),
          ),
        );
        await Future.delayed(Duration(seconds: 2));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DNI(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        print('Error al guardar los datos: $e');
        _mostrarMensaje("Error al guardar los datos");
      }
    }
  }

  void _onDominioChanged(String value) {
    // Verifica si el dominio no está vacío
    setState(() {
      _dominioValido = value.trim().isNotEmpty;
      _marcaRequerida = false; // Reset to default
      _modeloRequerido = false; // Reset to default
      _cilindradaRequerida = false; // Reset to default
    });

    // Borra la foto si existe
    if (infraccionesDatos.isNotEmpty) {
      infraccionesDatos.clear(); // Borra la lista de fotos
      setState(() {
        image = null; // O actualiza la variable de la foto si es necesario
      });
    }
  }

  // Método para verificar si los campos son válidos
  void _verificarCampos() {
    setState(() {
      _marcaRequerida =
          marcaController.text.trim().isEmpty && _camposRequeridos;
      _modeloRequerido =
          modeloController.text.trim().isEmpty && _camposRequeridos;
      _cilindradaRequerida =
          cilindradaController.text.trim().isEmpty && _camposRequeridos;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    final TextTheme texto = Theme.of(context).textTheme;
    final Size size = MediaQuery.of(context).size;
    _dominioValido = dominioController.text.trim().isNotEmpty;
    _camposRequeridos = dominioController.text.trim().isNotEmpty;
    return AppBar(
      automaticallyImplyLeading: true,
      backgroundColor: Colors.white,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.blue),
      toolbarHeight: 90.0,
      title: Text(
        'LISTADO',
        style: size.width >= 400
            ? texto.headlineLarge!
                .copyWith(color: Colors.blue, fontWeight: FontWeight.bold)
            : texto.headlineSmall!
                .copyWith(color: Colors.blue, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildBody() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: tipoControlesList.map((item) {
        return ListTile(
          title: Text(item.name),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _buildRadioButton(item, 'Sí', false),
              _buildRadioButton(item, 'No', true),
              SizedBox(width: 2),
              _buildCircleIndicator(item),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRadioButton(Item item, String label, bool value) {
    return Row(
      children: [
        Text(label),
        Radio<bool>(
          value: value,
          groupValue:
              item.isSelected, // This is controlling the selection state
          onChanged: (bool? newValue) {
            setState(() {
              item.isSelected = newValue;
            });
          },
        ),
        SizedBox(width: 20),
      ],
    );
  }

  Widget _buildCircleIndicator(Item item) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: Color(0xFF40A5DD), // Light blue border color
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          '${item.infracciones}', // Display 0 or 1
          style: TextStyle(
            color: Color(0xFF40A5DD), // Text color to match the border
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
              'DATOS DEL VEHÍCULO',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.lightBlue),
            ),
            SizedBox(width: 10),
            _buildTipoVehiculoDropdown(),
            SizedBox(height: 20),
            _buildDominio(),
            SizedBox(height: 20),
            _buildTextFieldWithRequired('MARCA:', marcaController),
            SizedBox(height: 20),
            _buildTextFieldWithRequired('MODELO:', modeloController),
            if (pktipo_vehiculo == 1)
              Column(
                children: [
                  SizedBox(height: 20),
                  _buildTextFieldWithRequired(
                    'CILINDRADA:',
                    cilindradaController,
                    isCilindrada: true,
                  ),
                ],
              ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTipoVehiculoDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 20),
        DropdownButtonFormField<int>(
          decoration: InputDecoration(labelText: "Tipo de Vehículo"),
          value: pktipo_vehiculo,
          items: _tiposVehiculoList.map((tipo) {
            return DropdownMenuItem<int>(
              value: tipo['pktipo_vehiculo'], // usás el ID
              child: Text(tipo['tipo_vehiculo']), // mostrás la descripción
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              pktipo_vehiculo = value!;
              cilindradaController.clear();
            });
          },
        ),
      ],
    );
  }

  Widget _buildDominio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: dominioController,
                onChanged:
                    _onDominioChanged, // Llama al método con el valor del dominio
                decoration: InputDecoration(
                  labelText: 'DOMINIO:',
                  border: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
              ),
            ),
            if (!_dominioValido) // Mostrar mensaje si el DNI no es válido
              Text(
                '(*requerido)',
                style: TextStyle(color: Colors.red),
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
        ),
        if (!_dominioValido &&
            _camposRequeridos) // Mostrar mensaje si el dominio no es válido
          Text(
            '(*requerido)',
            style: TextStyle(
                color: Colors.red, fontSize: 12), // Tamaño más pequeño
          ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isCilindrada = false, required bool required}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: TextStyle(color: Colors.black)),
        TextField(
          controller: controller,
          keyboardType: isCilindrada
              ? TextInputType.phone // Cambiar a TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            border: UnderlineInputBorder(
              borderSide:
                  BorderSide(color: Colors.lightBlue), // Cambiar a celeste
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
            onPressed: () {
              _sacarFoto(0);
            },
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VerFotoListado(
                  pkcontrol_moto: pkcontrol_moto,
                  // TODO: modificar para enviar la lista de archivos
                  foto: infraccionesDatos,
                ),
              ),
            ),
            icon: Icon(
              Icons.photo,
              color: Colors
                  .blue, // Asegúrate de que el color sea el mismo que el de la cmara
            ),
          ),
          Spacer(),
          ElevatedButton(
            onPressed: _dominioValido &
                    _camposRequeridos // Habilitar solo si el dominio es válido
                ? () {
                    _guardarDatos(); // Llama a la función para guardar los datos
                  }
                : null, // Deshabilitar si el dominio no es válido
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
            child: const Text(
              'GUARDAR',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldWithRequired(
      String label, TextEditingController controller,
      {bool isCilindrada = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(label, controller,
            isCilindrada: isCilindrada, required: _camposRequeridos),
        if (_camposRequeridos) // Mostrar mensaje si el campo es requerido
          Text(
            '(*requerido)',
            style: TextStyle(
                color: Colors.red, fontSize: 12), // Tamaño más pequeño
          ),
      ],
    );
  }
}

class Item {
  String name;
  bool? isSelected;
  int infracciones;
  int pktipo_control;

  Item(
      {required this.name,
      this.isSelected,
      this.infracciones = 0,
      this.pktipo_control = 0});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isSelected': isSelected,
      'infracciones': infracciones,
      'pktipo_control': pktipo_control,
    };
  }
}
