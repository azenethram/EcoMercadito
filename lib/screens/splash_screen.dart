
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    iniciarAplicacion();
  }

  // ESPERA Y DECIDE A QUÉ PANTALLA ENTRAR.
  Future<void> iniciarAplicacion() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final sesion = Supabase.instance.client.auth.currentSession;

    if (sesion != null) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE8FFF4),
              Color(0xFFC5FBEF),
              Color(0xFFA7EED5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // CÍRCULOS DECORATIVOS.
            Positioned(
              top: -80,
              right: -70,
              child: _circulo(230),
            ),
            Positioned(
              bottom: -90,
              left: -65,
              child: _circulo(250),
            ),

            // CONTENIDO PRINCIPAL.
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ILUSTRACIÓN DEL MERCADITO.
                  Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(55),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF16865B)
                              .withValues(alpha: 0.13),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_basket_rounded,
                          size: 112,
                          color: Color(0xFF16865B),
                        ),

                        Positioned(
                          top: 25,
                          left: 38,
                          child: _fruta('🥬', 35),
                        ),
                        Positioned(
                          top: 17,
                          child: _fruta('🍎', 38),
                        ),
                        Positioned(
                          top: 28,
                          right: 35,
                          child: _fruta('🥕', 32),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // NOMBRE DE LA APLICACIÓN.
                  const Text(
                    'EcoMercadito',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF075B43),
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Tu mercado local, siempre cerca de ti',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF527C69),
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 65),

                  // INDICADOR DE CARGA.
                  const SizedBox(
                    width: 38,
                    height: 38,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.5,
                      color: Color(0xFF16865B),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Cargando...',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF075B43),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Preparando tu experiencia',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF71877B),
                    ),
                  ),
                ],
              ),
            ),

            // VERSIÓN DE LA APLICACIÓN.
            const Positioned(
              bottom: 25,
              left: 0,
              right: 0,
              child: Text(
                'COMPRA LOCAL · CONSUME FRESCO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2,
                  color: Color(0xFF648A76),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circulo(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _fruta(String emoji, double size) {
    return Text(
      emoji,
      style: TextStyle(fontSize: size),
    );
  }
}
