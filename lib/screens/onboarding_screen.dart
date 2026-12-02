
import 'package:flutter/material.dart';

// COLORES DE ECOMERCADITO.
const Color verde = Color(0xFF15966B);
const Color verdeOscuro = Color(0xFF075B43);
const Color verdeClaro = Color(0xFFE1F7EC);
const Color fondo = Color(0xFFF0F8F4);
const Color texto = Color(0xFF263746);
const Color gris = Color(0xFF82908A);

// INFORMACIÓN DE CADA PÁGINA.
class OnboardingData {
  final String titulo;
  final String descripcion;
  final IconData icono;
  final String emoji;
  final Color color;

  const OnboardingData({
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.emoji,
    required this.color,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int paginaActual = 0;

  final List<OnboardingData> paginas = const [
    OnboardingData(
      titulo: 'Encuentra productos frescos cerca de ti',
      descripcion:
          'Descubre frutas, verduras y productos de calidad '
          'en los negocios de tu comunidad.',
      icono: Icons.location_on_rounded,
      emoji: '🥬',
      color: Color(0xFFDDF5E5),
    ),
    OnboardingData(
      titulo: 'Apoya el comercio de tu comunidad',
      descripcion:
          'Compra en tiendas locales, disfruta de productos '
          'frescos y fortalece los negocios de tu colonia.',
      icono: Icons.storefront_rounded,
      emoji: '🧺',
      color: Color(0xFFFFF0D8),
    ),
  ];

  void siguientePagina() {
    if (paginaActual < paginas.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void omitirOnboarding() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: Stack(
        children: [
          // DECORACIÓN DEL FONDO.
          Positioned(
            top: -75,
            right: -65,
            child: _circulo(230),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _circulo(250),
          ),

          SafeArea(
            child: Column(
              children: [
                // ENCABEZADO CON LOGO.
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: verdeClaro,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          color: verdeOscuro,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'EcoMercadito',
                        style: TextStyle(
                          color: verdeOscuro,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: omitirOnboarding,
                        child: const Text(
                          'Omitir',
                          style: TextStyle(
                            color: verdeOscuro,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // PÁGINAS DE PRESENTACIÓN.
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: paginas.length,
                    onPageChanged: (indice) {
                      setState(() {
                        paginaActual = indice;
                      });
                    },
                    itemBuilder: (context, indice) {
                      final pagina = paginas[indice];

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 18,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // ILUSTRACIÓN PRINCIPAL.
                            _ilustracion(pagina),

                            const SizedBox(height: 38),

                            // TÍTULO.
                            Text(
                              pagina.titulo,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: verdeOscuro,
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                                height: 1.25,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // DESCRIPCIÓN.
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                pagina.descripcion,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: gris,
                                  fontSize: 15,
                                  height: 1.7,
                                ),
                              ),
                            ),

                            const SizedBox(height: 28),

                            // ETIQUETA DECORATIVA.
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 17,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: const Color(0xFFE1EEE5),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.eco_rounded,
                                    color: verde,
                                    size: 17,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    'Compra local, consume fresco',
                                    style: TextStyle(
                                      color: verdeOscuro,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // INDICADORES DE PÁGINA.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    paginas.length,
                    (indice) {
                      final seleccionado = paginaActual == indice;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: seleccionado ? 30 : 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: seleccionado
                              ? verde
                              : verde.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // BOTÓN SIGUIENTE O COMENZAR.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: siguientePagina,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verde,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shadowColor: verde.withValues(alpha: 0.25),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            paginaActual == paginas.length - 1
                                ? 'Comenzar'
                                : 'Siguiente',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward_rounded),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ILUSTRACIÓN DE CADA PÁGINA.
  Widget _ilustracion(OnboardingData pagina) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      height: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: verdeOscuro.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // CÍRCULO DE COLOR.
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              color: pagina.color,
              shape: BoxShape.circle,
            ),
          ),

          // ICONO CENTRAL.
          Icon(
            pagina.icono,
            size: 110,
            color: verdeOscuro,
          ),

          // ELEMENTOS DECORATIVOS.
          Positioned(
            top: 32,
            left: 43,
            child: Text(
              pagina.emoji,
              style: const TextStyle(fontSize: 38),
            ),
          ),
          const Positioned(
            top: 40,
            right: 42,
            child: Text(
              '🍅',
              style: TextStyle(fontSize: 34),
            ),
          ),
          const Positioned(
            bottom: 35,
            right: 48,
            child: Text(
              '🥕',
              style: TextStyle(fontSize: 35),
            ),
          ),
          const Positioned(
            bottom: 33,
            left: 45,
            child: Icon(
              Icons.eco_rounded,
              size: 34,
              color: verde,
            ),
          ),
        ],
      ),
    );
  }

  // CÍRCULOS DECORATIVOS DEL FONDO.
  Widget _circulo(double tamanio) {
    return Container(
      width: tamanio,
      height: tamanio,
      decoration: BoxDecoration(
        color: const Color(0xFFBDEBD0).withValues(alpha: 0.25),
        shape: BoxShape.circle,
      ),
    );
  }
}
