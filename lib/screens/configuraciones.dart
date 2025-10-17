// screens/configuraciones_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../theme/colors.dart';

class ConfiguracionesScreen extends StatefulWidget {
  const ConfiguracionesScreen({super.key});

  @override
  State<ConfiguracionesScreen> createState() => _ConfiguracionesScreenState();
}

class _ConfiguracionesScreenState extends State<ConfiguracionesScreen> {
  bool _exportacionAutomatica = false;
  bool _notificaciones = true;
  bool _sincronizacionAuto = false;

  void _mostrarDialogoModoOscuro(bool nuevoValor, ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cambiar Modo'),
          content: Text(
            nuevoValor
                ? '¿Estás seguro de que quieres activar el modo oscuro?'
                : '¿Estás seguro de que quieres activar el modo claro?',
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
                themeProvider.setThemeMode(
                  nuevoValor ? ThemeMode.dark : ThemeMode.light,
                );
                Navigator.of(context).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      nuevoValor
                          ? 'Modo oscuro activado'
                          : 'Modo claro activado',
                    ),
                    backgroundColor: AppColors.primary,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text(
                'Cambiar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Configuraciones',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Contenido scrollable
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sección de Apariencia
                      _buildSeccion(
                        titulo: 'APARIENCIA',
                        context: context,
                        children: [
                          _buildItemConfiguracion(
                            icono: isDarkMode
                                ? Icons.dark_mode
                                : Icons.light_mode,
                            titulo: 'Modo Oscuro',
                            subtitulo: isDarkMode
                                ? 'Interfaz en modo oscuro'
                                : 'Interfaz en modo claro',
                            widget: Switch(
                              value: isDarkMode,
                              activeThumbColor: AppColors.primary,
                              onChanged: (value) {
                                _mostrarDialogoModoOscuro(value, themeProvider);
                              },
                            ),
                            context: context,
                          ),
                          _buildItemInformacion(
                            icono: Icons.palette,
                            titulo: 'Tema Actual',
                            valor: isDarkMode ? 'Oscuro' : 'Claro',
                            sinBorde: true,
                            context: context,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Sección de Exportación
                      _buildSeccion(
                        titulo: 'EXPORTACIÓN',
                        context: context,
                        children: [
                          _buildItemConfiguracion(
                            icono: Icons.autorenew,
                            titulo: 'Exportación Automática',
                            subtitulo:
                                'Exportar documentos actualizados automáticamente',
                            widget: Switch(
                              value: _exportacionAutomatica,
                              activeThumbColor: AppColors.primary,
                              onChanged: (value) {
                                setState(() {
                                  _exportacionAutomatica = value;
                                });

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      value
                                          ? 'Exportación automática activada'
                                          : 'Exportación automática desactivada',
                                    ),
                                    backgroundColor: AppColors.primary,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                            context: context,
                          ),
                          if (_exportacionAutomatica) ...[
                            _buildItemConfiguracion(
                              icono: Icons.notifications,
                              titulo: 'Notificaciones de Exportación',
                              subtitulo:
                                  'Recibir notificaciones cuando se exporten documentos',
                              widget: Switch(
                                value: _notificaciones,
                                activeThumbColor: AppColors.primary,
                                onChanged: (value) {
                                  setState(() {
                                    _notificaciones = value;
                                  });
                                },
                              ),
                              sinBorde: true,
                              context: context,
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Sección de Sincronización
                      _buildSeccion(
                        titulo: 'SINCRONIZACIÓN',
                        context: context,
                        children: [
                          _buildItemConfiguracion(
                            icono: Icons.cloud_sync,
                            titulo: 'Sincronización Automática',
                            subtitulo:
                                'Sincronizar cambios automáticamente con la nube',
                            widget: Switch(
                              value: _sincronizacionAuto,
                              activeThumbColor: AppColors.primary,
                              onChanged: (value) {
                                setState(() {
                                  _sincronizacionAuto = value;
                                });
                              },
                            ),
                            context: context,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Sección de Información
                      _buildSeccion(
                        titulo: 'INFORMACIÓN',
                        context: context,
                        children: [
                          _buildItemInformacion(
                            icono: Icons.info,
                            titulo: 'Versión de la App',
                            valor: '1.0.0',
                            context: context,
                          ),
                          _buildItemInformacion(
                            icono: Icons.update,
                            titulo: 'Última Actualización',
                            valor: '15 Nov 2024',
                            context: context,
                          ),
                          _buildItemInformacion(
                            icono: Icons.storage,
                            titulo: 'Espacio Utilizado',
                            valor: '45.2 MB / 1 GB',
                            sinBorde: true,
                            context: context,
                          ),
                        ],
                      ),

                      // Vista previa del tema
                      const SizedBox(height: 20),
                      _buildSeccion(
                        titulo: 'VISTA PREVIA',
                        context: context,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // Preview de card
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ThemeColors.card(context),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ThemeColors.shadow(context),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Texto Principal',
                                        style: TextStyle(
                                          color: ThemeColors.text(context),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Texto secundario de ejemplo',
                                        style: TextStyle(
                                          color: ThemeColors.textSecondary(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Preview de botones
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {},
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                        ),
                                        child: const Text(
                                          'Botón Primario',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {},
                                        child: Text(
                                          'Botón Secundario',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Botón de Guardar Configuraciones
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Configuraciones guardadas correctamente',
                        ),
                        backgroundColor: AppColors.primary,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Text(
                    "Guardar Configuraciones",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccion({
    required String titulo,
    required BuildContext context,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ThemeColors.textSecondary(context),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: ThemeColors.card(context),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: ThemeColors.shadow(context),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildItemConfiguracion({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required Widget widget,
    required BuildContext context,
    bool sinBorde = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: sinBorde
            ? null
            : Border(
                bottom: BorderSide(
                  color: ThemeColors.divider(context),
                  width: 1,
                ),
              ),
      ),
      child: ListTile(
        leading: Icon(icono, color: AppColors.primary),
        title: Text(
          titulo,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: ThemeColors.text(context),
          ),
        ),
        subtitle: Text(
          subtitulo,
          style: TextStyle(
            fontSize: 14,
            color: ThemeColors.textSecondary(context),
          ),
        ),
        trailing: widget,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  Widget _buildItemInformacion({
    required IconData icono,
    required String titulo,
    required String valor,
    required BuildContext context,
    bool sinBorde = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: sinBorde
            ? null
            : Border(
                bottom: BorderSide(
                  color: ThemeColors.divider(context),
                  width: 1,
                ),
              ),
      ),
      child: ListTile(
        leading: Icon(icono, color: AppColors.primary),
        title: Text(
          titulo,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: ThemeColors.text(context),
          ),
        ),
        trailing: Text(
          valor,
          style: TextStyle(
            fontSize: 14,
            color: ThemeColors.textSecondary(context),
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
