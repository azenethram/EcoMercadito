
import 'package:flutter/material.dart';

// Colores de EcoMercadito.
const Color verdeConexion = Color(0xFFC5FBEF);
const Color verdeBotonConexion = Color(0xFF40E8B5);
const Color textoConexion = Color(0xFF263746);

// Pantalla que informa al usuario que no tiene conexión.
class NoConnectionScreen extends StatelessWidget {
  const NoConnectionScreen({super.key});

  // Regresa a la pantalla anterior.
  void reintentar(BuildContext context) {
    Navigator.pop(context);
  }

  // Sale de la pantalla de conexión.
  void salir(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: verdeConexion,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ilustración de conexión interrumpida.
              Container(
                width: 230,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.wifi_off,
                  size: 110,
                  color: Color(0xFF16865B),
                ),
              ),

              const SizedBox(height: 35),

              // Título del mensaje.
              const Text(
                'Sin conexión a internet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: textoConexion,
                ),
              ),

              const SizedBox(height: 15),

              // Explicación del problema.
              const Text(
                'No pudimos conectarnos a internet. '
                'Verifica tu conexión e inténtalo nuevamente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: textoConexion,
                ),
              ),

              const SizedBox(height: 40),

              // Botón para intentar nuevamente.
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => reintentar(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: verdeBotonConexion,
                    foregroundColor: textoConexion,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Reintentar',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Botón para salir.
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: () => salir(context),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF0F2F4),
                    foregroundColor: textoConexion,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Salir',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
