class Documento {
  final String id;
  String nombre;
  bool seleccionado;

  Documento({
    required this.id,
    required this.nombre,
    this.seleccionado = false,
  });
}
