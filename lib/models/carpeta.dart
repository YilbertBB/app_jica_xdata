import '../providers/documento_provider.dart';

class Carpeta {
  final String id;
  final String nombre;
  bool seleccionado;
  final List<DocumentoProvider> documentos;

  Carpeta({
    required this.id,
    required this.nombre,
    this.seleccionado = false,
    List<DocumentoProvider>? documentos,
  }) : documentos = documentos ?? [];
}
