import 'package:app_jica/screens/session/login.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/carpeta_provider.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'screens/importar_datos_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CarpetaProvider()),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ), // Agrega el ThemeProvider
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "XDATA",
          theme: AppTheme.lightTheme, // Tema claro
          darkTheme: AppTheme.darkTheme, // Tema oscuro
          themeMode: themeProvider.themeMode, // Modo actual del tema
          home: const ImportarDatosScreen(),
        );
      },
    );
  }
}
