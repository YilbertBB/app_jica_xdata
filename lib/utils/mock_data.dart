import '../models/carpeta.dart';
import '../models/documento.dart';
import '../providers/documento_provider.dart';

class MockData {
  static List<Carpeta> cargarCarpetas() {
    return [
      Carpeta(
        id: "1",
        nombre: "Carpeta A",
        documentos: [
          DocumentoProvider(
            documento: Documento(id: "d1", nombre: "Informe Enero.xlsx"),
          ),
          DocumentoProvider(
            documento: Documento(id: "d2", nombre: "Informe Febrero.xlsx"),
          ),
        ],
      ),
      Carpeta(
        id: "2",
        nombre: "Carpeta B",
        documentos: [
          DocumentoProvider(
            documento: Documento(id: "d3", nombre: "Planificación 2025.xlsx"),
          ),
          DocumentoProvider(
            documento: Documento(id: "d4", nombre: "Presupuesto.xlsx"),
          ),
          DocumentoProvider(
            documento: Documento(id: "d5", nombre: "Gastos.xlsx"),
          ),
        ],
      ),
    ];
  }
}
