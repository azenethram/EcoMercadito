
import 'package:flutter/material.dart';

// Colores de EcoMercadito.
const Color verdeResultados = Color(0xFFC5FBEF);
const Color verdeBotonResultados = Color(0xFF40E8B5);
const Color textoResultados = Color(0xFF263746);

// Pantalla que informa que no se encontraron productos.
class NoResultsScreen extends StatelessWidget {
  const NoResultsScreen({super.key});

  // Regresa a la pantalla anterior para realizar otra búsqueda.
  void volverBuscar(BuildContext context) {
    Navigator.pop(context);
  }

  // Regresa a la pantalla principal.
  void irInicio(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: verdeResultados,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ilustración de búsqueda sin resultados.
              Container(
                width: 230,
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.search_off,
                  size: 110,
                  color: Color(0xFF16865B),
                ),
              ),

              const SizedBox(height: 35),

              // Título de la pantalla.
              const Text(
                'No encontramos resultados',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: textoResultados,
                ),
              ),

              const SizedBox(height: 15),

              // Mensaje para el usuario.
              const Text(
                'Lo sentimos, no encontramos productos '
                'que coincidan con tu búsqueda. '
                'Intenta con otro nombre.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: textoResultados,
                ),
              ),

              const SizedBox(height: 40),

              // Botón para regresar a buscar.
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => volverBuscar(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: verdeBotonResultados,
                    foregroundColor: textoResultados,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Volver a buscar',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Botón para regresar al inicio.
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: () => irInicio(context),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF0F2F4),
                    foregroundColor: textoResultados,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Ir al inicio',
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
