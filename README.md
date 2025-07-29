# cuidar_la_vida

A new Flutter project.


ListadoScreen (StatefulWidget)
Pantalla principal que muestra:

Lista de tipos de controles (infracciones) con opción Sí/No.
Formulario para datos de la moto (dominio, marca, modelo, cilindrada).
Botones para sacar fotos y ver fotos tomadas.
Botón para guardar datos (activo sólo si se completan campos obligatorios).

VerFotoListado (StatefulWidget)
Pantalla para visualizar fotos tomadas, con opción para eliminar cada una.

ListadoData (ChangeNotifier)
Maneja estado local de fotos y datos relacionados (pkpersona_app, pkmoto_app, latitud, longitud).

DataCubit (Cubit)
Controla estado global para DNI, permitiendo guardarlo y borrarlo.

2. Flujo de datos y estados
Al iniciar ListadoScreen:
Se cargan datos del DNI y moto recibidos como parámetros.
Se obtienen tipos de controles desde backend para mostrar en lista.
Usuario ingresa dominio y consulta datos de moto en backend:
Si encuentra datos, los muestra (marca, modelo, cilindrada).
Si no, marca esos campos como requeridos para completar manualmente.
Usuario selecciona infracciones con radio buttons (Sí/No).
La lista mantiene cuántas infracciones hay por tipo.
Usuario puede sacar fotos (se agregan a lista infraccionesDatos).
Puede verlas en VerFotoListado y eliminar si quiere.

Al guardar:

Se valida que haya fotos y campos obligatorios completos.
Se envían datos al backend usando la función cargarControlMoto con multipart/form-data, incluyendo fotos e infracciones marcadas.

3. Uso de Cubit
DataCubit guarda el DNI en un estado global, facilitando el acceso y actualización desde distintas pantallas.
En ListadoScreen podés leer y actualizar DNI con:
context.read<DataCubit>().guardarDni(nuevoDni);
o borrar con:
context.read<DataCubit>().borrarDni();

4. Experiencia
Lista de infracciones con radio buttons para marcar "Sí" o "No".
Indicador circular mostrando cantidad de infracciones.
Validaciones visuales para campos obligatorios.
Botones para cámara y galería de fotos con manejo sencillo.
Mensajes emergentes para errores y confirmaciones.





+-----------------+
|   Pantalla DNI  |  <--- Usuario ingresa DNI
|  (DniScreen)    |
+-----------------+
         |
         |---> Consulta backend con DNI (traerDni)
         |
         |--- Si datos encontrados:
         |         - Muestra campos con datos (no editables)
         |--- Si no hay datos:
         |         - Campos vacíos editables para ingresar info
         |
         |--- Validación campos (nombre, apellido, teléfono)
         |
         V
+-----------------+
| Botón Continuar  | -- solo habilitado si campos válidos
+-----------------+
         |
         V
+-----------------------+
| Pantalla Listado Multas|
| (OjoScreen)           |
+-----------------------+
         |
         |---> Consulta backend con pkpersona_app (traerControles)
         |
         |---> Lista las multas/controles (tipo, fecha, persona)
         |
         |---> Usuario selecciona multa
         |
         V
+-----------------------+
| Pantalla Fotos         |
| (VerFotoListado)       |
+-----------------------+
         |
         |---> Muestra fotos asociadas a la multa
         |---> Permite ver foto en grande y eliminar fotos
         |
         V
        FIN / retorno a Listado Multas


## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
