import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../models/carpeta.dart';
import '../providers/documento_provider.dart';
import '../providers/carpeta_provider.dart';
import 'session/login.dart';

class DocumentosScreen extends StatefulWidget {
  final Carpeta carpeta;
  const DocumentosScreen({super.key, required this.carpeta});

  @override
  State<DocumentosScreen> createState() => _DocumentosScreenState();
}

class _DocumentosScreenState extends State<DocumentosScreen> {
  bool _todosSeleccionados = false;

  // Eliminamos didChangeDependencies y movemos la lógica al build

  void _actualizarEstadoSeleccionTodos(CarpetaProvider carpetaProvider) {
    final documentos = _getDocumentosDeCarpeta(carpetaProvider);

    if (mounted) {
      setState(() {
        _todosSeleccionados =
            documentos.isNotEmpty &&
            documentos.every((doc) => doc.seleccionado);
      });
    }
  }

  List<DocumentoProvider> _getDocumentosDeCarpeta(
    CarpetaProvider carpetaProvider,
  ) {
    try {
      final carpeta = carpetaProvider.carpetas.firstWhere(
        (c) => c.id == widget.carpeta.id,
      );
      return carpeta.documentos;
    } catch (e) {
      return [];
    }
  }

  void _seleccionarTodos(CarpetaProvider carpetaProvider) {
    final documentos = _getDocumentosDeCarpeta(carpetaProvider);

    if (documentos.isEmpty) return;

    bool nuevoEstado = !_todosSeleccionados;

    for (var doc in documentos) {
      if (doc.seleccionado != nuevoEstado) {
        doc.toggleSeleccion();
      }
    }

    // Actualizamos el estado local después de cambiar los documentos
    _actualizarEstadoSeleccionTodos(carpetaProvider);
  }

  void _eliminarSeleccionados(CarpetaProvider carpetaProvider) {
    final documentos = _getDocumentosDeCarpeta(carpetaProvider);
    final seleccionados = documentos.where((d) => d.seleccionado).toList();

    if (seleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay documentos seleccionados para eliminar'),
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
          title: const Text('Eliminar Documentos Seleccionados'),
          content: Text(
            '¿Estás seguro de que quieres eliminar ${seleccionados.length} documento(s)?',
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
                _eliminarDocumentosSeleccionados(
                  seleccionados,
                  carpetaProvider,
                );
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

  void _eliminarDocumentosSeleccionados(
    List<DocumentoProvider> seleccionados,
    CarpetaProvider carpetaProvider,
  ) {
    for (var doc in seleccionados) {
      carpetaProvider.eliminarDocumento(widget.carpeta.id, doc.documento.id);
    }

    // Actualizamos el estado después de eliminar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _actualizarEstadoSeleccionTodos(carpetaProvider);
      }
    });
  }

  void _mostrarBottomSheetAgregar() {
    // Usamos Provider.of dentro de la función cuando se ejecuta, no en initState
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
              const Text(
                'Agregar Nuevo Documento',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF114733),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ingresa el nombre del nuevo documento',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nombreController,
                decoration: InputDecoration(
                  hintText: 'Nombre del documento',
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
              Row(
                children: [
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
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (nombreController.text.trim().isNotEmpty) {
                          carpetaProvider.agregarDocumento(
                            widget.carpeta.id,
                            nombreController.text.trim(),
                          );
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Documento "${nombreController.text}" creado',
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

  void _mostrarDialogoEliminar(
    DocumentoProvider docProvider,
    String nombreDocumento,
  ) {
    final carpetaProvider = Provider.of<CarpetaProvider>(
      context,
      listen: false,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Documento'),
          content: Text(
            '¿Estás seguro de que quieres eliminar el documento "$nombreDocumento"?',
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
                carpetaProvider.eliminarDocumento(
                  widget.carpeta.id,
                  docProvider.documento.id,
                );
                Navigator.of(context).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Documento "$nombreDocumento" eliminado'),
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

  void _editarDocumento(DocumentoProvider docProvider) {
    final nombreController = TextEditingController(
      text: docProvider.documento.nombre,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Editar Documento'),
          content: TextField(
            controller: nombreController,
            decoration: const InputDecoration(
              hintText: 'Nombre del documento',
              border: OutlineInputBorder(),
            ),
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
                _actualizarNombreDocumento(docProvider, nombreController.text);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF114733),
              ),
              child: const Text(
                'Guardar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _actualizarNombreDocumento(
    DocumentoProvider docProvider,
    String nuevoNombre,
  ) {
    if (nuevoNombre.trim().isNotEmpty) {
      docProvider.actualizarNombre(nuevoNombre.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Documento actualizado'),
          backgroundColor: Color(0xFF114733),
          duration: Duration(seconds: 2),
        ),
      );
    }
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
    return Consumer<CarpetaProvider>(
      builder: (context, carpetaProvider, _) {
        final documentos = _getDocumentosDeCarpeta(carpetaProvider);
        final cantidadSeleccionados = documentos
            .where((d) => d.seleccionado)
            .length;

        // Actualizamos el estado de selección todos cuando se construye el widget
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final todosSeleccionados =
              documentos.isNotEmpty &&
              documentos.every((doc) => doc.seleccionado);
          if (_todosSeleccionados != todosSeleccionados && mounted) {
            setState(() {
              _todosSeleccionados = todosSeleccionados;
            });
          }
        });

        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF114733),
            elevation: 0,
            title: SvgPicture.asset("assets/logo oficial.svg", height: 35),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            actions: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: _mostrarBottomSheetAgregar,
                    icon: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header de la carpeta
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.folder,
                        color: Color(0xFF114733),
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.carpeta.nombre,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Header de selección
                if (documentos.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => _seleccionarTodos(carpetaProvider),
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
                        if (cantidadSeleccionados > 0)
                          Row(
                            children: [
                              Text(
                                '${cantidadSeleccionados}seleccionado(s)',
                                style: const TextStyle(
                                  color: Color(0xFF114733),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    _eliminarSeleccionados(carpetaProvider),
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

                // Lista de documentos
                Expanded(
                  child: documentos.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.description,
                                  size: 60,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'No hay documentos',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Presiona el botón + para agregar\ntu primer documento',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: _mostrarBottomSheetAgregar,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF114733),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                  ),
                                  child: const Text(
                                    'Agregar Documento',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 4),
                          itemCount: documentos.length,
                          itemBuilder: (context, index) {
                            final docProvider = documentos[index];
                            return ChangeNotifierProvider.value(
                              value: docProvider,
                              child: Consumer<DocumentoProvider>(
                                builder: (context, doc, _) {
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 2,
                                      horizontal: 4,
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 0,
                                          ),
                                      leading: Checkbox(
                                        activeColor: const Color.fromARGB(
                                          255,
                                          75,
                                          75,
                                          75,
                                        ),
                                        value: doc.seleccionado,
                                        onChanged: (_) {
                                          doc.toggleSeleccion();
                                          // Actualizamos el estado después de cambiar
                                          _actualizarEstadoSeleccionTodos(
                                            carpetaProvider,
                                          );
                                        },
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      title: Row(
                                        children: [
                                          SvgPicture.asset(
                                            "assets/excel_icon.svg",
                                            height: 20,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              doc.documento.nombre,
                                              style: const TextStyle(
                                                fontSize: 14,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 120,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              onPressed: () =>
                                                  _editarDocumento(doc),
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.black87,
                                                size: 18,
                                              ),
                                              padding: const EdgeInsets.all(4),
                                              constraints: const BoxConstraints(
                                                minWidth: 32,
                                                minHeight: 32,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () {},
                                              icon: const Icon(
                                                Icons.upload,
                                                color: Colors.black87,
                                                size: 18,
                                              ),
                                              padding: const EdgeInsets.all(4),
                                              constraints: const BoxConstraints(
                                                minWidth: 32,
                                                minHeight: 32,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  _mostrarDialogoEliminar(
                                                    doc,
                                                    doc.documento.nombre,
                                                  ),
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.black87,
                                                size: 18,
                                              ),
                                              padding: const EdgeInsets.all(4),
                                              constraints: const BoxConstraints(
                                                minWidth: 32,
                                                minHeight: 32,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      minLeadingWidth: 0,
                                      minVerticalPadding: 8,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),

                // Botón de importar
                if (documentos.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF114733),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () {
                          final seleccionados = documentos
                              .where((d) => d.seleccionado)
                              .toList();
                          debugPrint(
                            "Documentos seleccionados: ${seleccionados.length}",
                          );

                          if (seleccionados.isNotEmpty) {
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
                        child: const Text(
                          "Importar datos",
                          style: TextStyle(fontSize: 15, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
