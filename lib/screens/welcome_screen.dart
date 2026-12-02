

import 'package:flutter/material.dart';

// WIDGET DE LA PANTALLA DE BIENVENIDA.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // SCAFFOLD PROPORCIONA LA ESTRUCTURA PRINCIPAL.
    return Scaffold(
      // COLOR DE FONDO DE LA PANTALLA.
      backgroundColor: const Color(0xFFF5F8F4),

      // CENTRA EL CONTENIDO EN LA PANTALLA.
      body: Center(
        child: Padding(
          // AGREGA ESPACIO ALREDEDOR DEL CONTENIDO.
          padding: const EdgeInsets.all(28),

          child: Column(
            // ORGANIZA LOS ELEMENTOS VERTICALMENTE.
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // CONTENEDOR DEL ICONO PRINCIPAL.
              Container(
                width: 125,
                height: 125,

                decoration: BoxDecoration(
                  color: const Color(0xFFE1F1E5),
                  borderRadius: BorderRadius.circular(35),
                ),

                // ICONO REPRESENTATIVO DE LOS COMERCIOS.
                child: const Icon(
                  Icons.storefront,
                  size: 75,
                  color: Color(0xFF398653),
                ),
              ),

              const SizedBox(height: 30),

              // NOMBRE DE LA APLICACIÓN.
              const Text(
                'EcoMercadito',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF245C3A),
                ),
              ),

              const SizedBox(height: 12),

              // DESCRIPCIÓN O LEMA DEL PROYECTO.
              const Text(
                'Compra cerca, apoya lo local.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 40),

              // BOTÓN PARA INGRESAR A LA APLICACIÓN.
              SizedBox(
                width: double.infinity,
                height: 55,

                child: FilledButton(
                  // AL PRESIONAR, NAVEGA A LA PANTALLA PRINCIPAL.
                  onPressed: () {
                    Navigator.pushReplacementNamed(
                      context,
                      '/home',
                    );
                  },

                  // TEXTO E ICONO DEL BOTÓN.
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Comenzar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // MENSAJE INFERIOR DE LA APLICACIÓN.
              const Text(
                'Apoyando a los pequeños negocios de tu comunidad 💚',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
