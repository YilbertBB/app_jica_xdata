import 'package:flutter/foundation.dart';
import '../models/documento.dart';

class DocumentoProvider extends ChangeNotifier {
  final Documento documento;

  DocumentoProvider({required this.documento});

  bool get seleccionado => documento.seleccionado;

  void actualizarNombre(String nuevoNombre) {
    documento.nombre = nuevoNombre;
    notifyListeners();
  }

  void toggleSeleccion() {
    documento.seleccionado = !documento.seleccionado;
    notifyListeners();
  }
}
