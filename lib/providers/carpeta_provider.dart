import 'package:flutter/foundation.dart';
import '../models/carpeta.dart';
import '../models/documento.dart';
import '../providers/documento_provider.dart';
import '../utils/mock_data.dart';

class CarpetaProvider extends ChangeNotifier {
  List<Carpeta> _carpetas = [];

  List<Carpeta> get carpetas => _carpetas;

  CarpetaProvider() {
    cargarCarpetas();
  }

  void cargarCarpetas() {
    _carpetas = MockData.cargarCarpetas();
    notifyListeners();
  }

  void toggleCarpetaSeleccion(String id) {
    final carpeta = _carpetas.firstWhere((c) => c.id == id);
    carpeta.seleccionado = !carpeta.seleccionado;
    notifyListeners();
  }

  // Método para agregar documentos a una carpeta
  void agregarDocumento(String carpetaId, String nombreDocumento) {
    final carpeta = _carpetas.firstWhere((c) => c.id == carpetaId);
    final nuevoDocumento = DocumentoProvider(
      documento: Documento(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nombre: nombreDocumento,
        seleccionado: false,
      ),
    );
    carpeta.documentos.add(nuevoDocumento);
    notifyListeners();
  }

  void eliminarDocumento(String carpetaId, String docId) {
    final carpeta = _carpetas.firstWhere((c) => c.id == carpetaId);
    carpeta.documentos.removeWhere((d) => d.documento.id == docId);
    notifyListeners();
  }

  void agregarCarpeta(String nombre) {
    final nuevaCarpeta = Carpeta(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombre,
      documentos: [],
      seleccionado: false,
    );

    _carpetas.add(nuevaCarpeta);
    notifyListeners();
  }

  void eliminarCarpeta(String id) {
    _carpetas.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  /// 🔹 Devuelve todos los documentos seleccionados globalmente
  List<DocumentoProvider> getDocumentosSeleccionados() {
    return _carpetas
        .expand((c) => c.documentos.where((d) => d.seleccionado))
        .toList();
  }

  /// 🔹 Devuelve todas las carpetas seleccionadas
  List<Carpeta> getCarpetasSeleccionadas() {
    return _carpetas.where((c) => c.seleccionado).toList();
  }
}
