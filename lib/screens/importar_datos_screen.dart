import 'package:app_jica/screens/configuraciones.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../models/carpeta.dart';
import '../providers/carpeta_provider.dart';
import 'documentos_screen.dart';
import 'session/login.dart';

class ImportarDatosScreen extends StatefulWidget {
  const ImportarDatosScreen({super.key});

  @override
  State<ImportarDatosScreen> createState() => _ImportarDatosScreenState();
}

class _ImportarDatosScreenState extends State<ImportarDatosScreen> {
  bool _todosSeleccionados = false;

  @override
  void initState() {
    super.initState();
    _actualizarEstadoSeleccionTodos();
  }

  void _actualizarEstadoSeleccionTodos() {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );
    setState(() {
      _todosSeleccionados =
          carpetaProvider.carpetas.isNotEmpty &&
          carpetaProvider.carpetas.every((carpeta) => carpeta.seleccionado);
    });
  }

  void _seleccionarTodos() {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );
    bool nuevoEstado = !_todosSeleccionados;

    for (var carpeta in carpetaProvider.carpetas) {
      carpetaProvider.toggleCarpetaSeleccion(carpeta.id);
    }

    setState(() {
      _todosSeleccionados = nuevoEstado;
    });
  }

  void _eliminarSeleccionados() {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );
    final seleccionados = carpetaProvider.carpetas
        .where((c) => c.seleccionado)
        .toList();

    if (seleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay carpetas seleccionadas para eliminar'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Carpetas Seleccionadas'),
          content: Text(
            '¿Estás seguro de que quieres eliminar ${seleccionados.length} carpeta(s)?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _eliminarCarpetasSeleccionadas(seleccionados);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Eliminar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _eliminarCarpetasSeleccionadas(List<Carpeta> seleccionadas) {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );

    for (var carpeta in seleccionadas) {
      carpetaProvider.eliminarCarpeta(carpeta.id);
    }

    setState(() {
      _todosSeleccionados = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${seleccionadas.length} carpeta(s) eliminada(s)'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'DESHACER',
          textColor: Colors.white,
          onPressed: () {
            // Aquí podrías implementar la funcionalidad de deshacer si tu provider lo soporta
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Funcionalidad de deshacer no implementada'),
                backgroundColor: Colors.grey,
              ),
            );
          },
        ),
      ),
    );
  }

  void _mostrarBottomSheetAgregar() {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );
    final nombreController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.4,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header del BottomSheet
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Título
              const Text(
                'Agregar Nueva Carpeta',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF114733),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ingresa el nombre de la nueva carpeta',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Campo de texto para el nombre
              TextField(
                controller: nombreController,
                decoration: InputDecoration(
                  hintText: 'Nombre de la carpeta',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF114733)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Botones de acción
              Row(
                children: [
                  // Botón Cancelar
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),

                  // Botón Crear
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (nombreController.text.trim().isNotEmpty) {
                          carpetaProvider.agregarCarpeta(
                            nombreController.text.trim(),
                          );
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Carpeta "${nombreController.text}" creada',
                              ),
                              backgroundColor: const Color(0xFF114733),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF114733),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Crear',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDialogoEliminar(String carpetaId, String nombreCarpeta) {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Carpeta'),
          content: Text(
            '¿Estás seguro de que quieres eliminar la carpeta "$nombreCarpeta"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                carpetaProvider.eliminarCarpeta(carpetaId);
                Navigator.of(context).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Carpeta "$nombreCarpeta" eliminada'),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Eliminar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _cerrarSesion() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cerrar Sesión'),
          content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                _confirmarCerrarSesion();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF114733),
              ),
              child: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmarCerrarSesion() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesión cerrada exitosamente'),
        backgroundColor: Color(0xFF114733),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final carpetaProvider = Provider.of<CarpetaProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114733),
        elevation: 0,
        title: Row(
          children: [SvgPicture.asset("assets/logo oficial.svg", height: 35)],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ConfiguracionesScreen()),
            ),
            icon: Icon(Icons.settings, color: Colors.white),
          ),
          if (carpetaProvider.carpetas.isNotEmpty)
            Row(
              children: [
                IconButton(
                  onPressed: _mostrarBottomSheetAgregar,
                  icon: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            )
          else
            IconButton(
              onPressed: _mostrarBottomSheetAgregar,
              icon: const Icon(Icons.add, color: Colors.white),
            ),
          // Botón de cerrar sesión
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'logout') {
                _cerrarSesion();
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            if (carpetaProvider.carpetas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _seleccionarTodos,
                      icon: Icon(
                        _todosSeleccionados
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: const Color(0xFF114733),
                      ),
                    ),
                    Text(
                      _todosSeleccionados
                          ? 'Deseleccionar todos'
                          : 'Seleccionar todos',
                      style: const TextStyle(
                        color: Color(0xFF114733),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (carpetaProvider.carpetas.any((c) => c.seleccionado))
                      Row(
                        children: [
                          Text(
                            '${carpetaProvider.carpetas.where((c) => c.seleccionado).length} seleccionado(s)',
                            style: const TextStyle(
                              color: Color(0xFF114733),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          IconButton(
                            onPressed: _eliminarSeleccionados,
                            icon: const Icon(
                              Icons.delete,
                              color: Color(0xFF114733),
                            ),
                            tooltip: 'Eliminar seleccionados',
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            Expanded(
              child: carpetaProvider.carpetas.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No hay carpetas',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Presiona el botón + para crear tu primera carpeta',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _mostrarBottomSheetAgregar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF114733),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: const Text(
                              'Crear Primera Carpeta',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: carpetaProvider.carpetas.length,
                      itemBuilder: (context, index) {
                        final carpeta = carpetaProvider.carpetas[index];
                        return ListTile(
                          leading: Checkbox(
                            activeColor: const Color.fromARGB(255, 75, 75, 75),
                            value: carpeta.seleccionado,
                            onChanged: (_) {
                              carpetaProvider.toggleCarpetaSeleccion(
                                carpeta.id,
                              );
                              _actualizarEstadoSeleccionTodos();
                            },
                          ),
                          title: Row(
                            children: [
                              const Icon(
                                Icons.folder,
                                color: Color(0xFF114733),
                              ),
                              const SizedBox(width: 8),
                              Text(carpeta.nombre),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.upload),
                              ),
                              IconButton(
                                onPressed: () => _mostrarDialogoEliminar(
                                  carpeta.id,
                                  carpeta.nombre,
                                ),
                                icon: const Icon(Icons.delete),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DocumentosScreen(carpeta: carpeta),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
            const SizedBox(height: 20),
            if (carpetaProvider.carpetas.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF114733),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: const Icon(Icons.download),
                  label: const Text(
                    "Importar datos",
                    style: TextStyle(fontSize: 16),
                  ),
                  onPressed: () {
                    final seleccionados = carpetaProvider
                        .getDocumentosSeleccionados();

                    if (seleccionados.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("No hay documentos seleccionados"),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    } else {
                      for (var doc in seleccionados) {
                        debugPrint("Importando: ${doc.documento.nombre}");
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Importando ${seleccionados.length} documentos...",
                          ),
                          backgroundColor: const Color(0xFF114733),
                        ),
                      );
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
