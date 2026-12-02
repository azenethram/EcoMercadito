
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// COLORES DE ECOMERCADITO.
const Color verdeLogin = Color(0xFFC5FBEF);
const Color verdeBotonLogin = Color(0xFF40E8B5);
const Color verdeTextoLogin = Color(0xFF48A99D);
const Color textoLogin = Color(0xFF263746);
const Color verdeOscuroLogin = Color(0xFF16865B);
const Color fondoLogin = Color(0xFFF0FAF5);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController correoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final SupabaseClient supabase = Supabase.instance.client;

  bool ocultarPassword = true;
  bool cargando = false;
  bool enviandoRecuperacion = false;

  // INICIAR SESIÓN CON SUPABASE.
  Future<void> iniciarSesion() async {
    final correo = correoController.text.trim();
    final password = passwordController.text;

    if (correo.isEmpty || password.isEmpty) {
      mostrarMensaje('Completa todos los campos.');
      return;
    }

    setState(() => cargando = true);

    try {
      await supabase.auth.signInWithPassword(
        email: correo,
        password: password,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
      );
    } on AuthException catch (error) {
      mostrarMensaje(error.message);
    } catch (_) {
      mostrarMensaje('Ocurrió un error al iniciar sesión.');
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  // RECUPERAR CONTRASEÑA MEDIANTE CORREO.
  Future<void> recuperarPassword() async {
    final correo = correoController.text.trim();

    if (correo.isEmpty || !correo.contains('@')) {
      mostrarMensaje('Primero escribe tu correo electrónico.');
      return;
    }

    setState(() => enviandoRecuperacion = true);

    try {
      await supabase.auth.resetPasswordForEmail(
        correo,
        redirectTo: 'http://localhost:3000',
      );

      if (!mounted) return;

      mostrarMensaje(
        'Si el correo está registrado, recibirás instrucciones para restablecer tu contraseña.',
      );
    } on AuthException catch (error) {
      mostrarMensaje(error.message);
    } catch (_) {
      mostrarMensaje(
        'No se pudo enviar el correo. Inténtalo nuevamente.',
      );
    } finally {
      if (mounted) {
        setState(() => enviandoRecuperacion = false);
      }
    }
  }

  // MOSTRAR MENSAJES.
  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        backgroundColor: verdeOscuroLogin,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  @override
  void dispose() {
    correoController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ELEMENTO DECORATIVO.
  Widget fruta(String emoji, double size) {
    return Text(
      emoji,
      style: TextStyle(fontSize: size),
    );
  }

  // CAMPO DE TEXTO PERSONALIZADO.
  Widget campoTexto({
    required String titulo,
    required String hint,
    required IconData icono,
    required TextEditingController controller,
    bool password = false,
    TextInputType tipo = TextInputType.text,
    Widget? sufijo,
    TextInputAction accion = TextInputAction.next,
    Iterable<String>? autofillHints,
    VoidCallback? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: textoLogin,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          obscureText: password,
          keyboardType: tipo,
          textInputAction: accion,
          autofillHints: autofillHints,
          onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF9AA9A1),
              fontSize: 14,
            ),
            prefixIcon: Icon(
              icono,
              color: verdeTextoLogin,
              size: 21,
            ),
            suffixIcon: sufijo,
            filled: true,
            fillColor: const Color(0xFFF5FAF7),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFE4EFE8),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: verdeTextoLogin,
                width: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoLogin,
      body: Stack(
        children: [
          // FONDO DECORATIVO.
          Positioned(
            top: -100,
            left: -80,
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                color: verdeLogin.withValues(alpha: 0.75),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            top: 130,
            right: -90,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF4E6).withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: verdeLogin.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 25,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 440,
                  ),
                  child: Column(
                    children: [
                      // ENCABEZADO Y LOGOTIPO.
                      const SizedBox(height: 10),

                      Container(
                        width: 105,
                        height: 105,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFB9F5DF),
                              Color(0xFFE2F9ED),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: verdeOscuroLogin.withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.shopping_basket_rounded,
                          color: verdeOscuroLogin,
                          size: 65,
                        ),
                      ),

                      const SizedBox(height: 14),

                      const Text(
                        'EcoMercadito',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: verdeOscuroLogin,
                          letterSpacing: 0.4,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Tu mercado local, siempre cerca de ti',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF71877B),
                        ),
                      ),

                      const SizedBox(height: 13),

                      // DECORACIÓN DE FRUTAS.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          fruta('🥬', 25),
                          const SizedBox(width: 13),
                          fruta('🍅', 25),
                          const SizedBox(width: 13),
                          fruta('🥕', 25),
                          const SizedBox(width: 13),
                          fruta('🍋', 25),
                          const SizedBox(width: 13),
                          fruta('🥑', 25),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // TARJETA PRINCIPAL.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 30,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xFFE4F1E9),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: verdeOscuroLogin.withValues(
                                alpha: 0.09,
                              ),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // TÍTULO.
                            const Text(
                              '¡Bienvenido de nuevo!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: textoLogin,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Inicia sesión y descubre los productos de tu comunidad.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: Color(0xFF84938A),
                              ),
                            ),

                            const SizedBox(height: 28),

                            // CORREO ELECTRÓNICO.
                            campoTexto(
                              titulo: 'Correo electrónico',
                              hint: 'ejemplo@correo.com',
                              icono: Icons.email_outlined,
                              controller: correoController,
                              tipo: TextInputType.emailAddress,
                              accion: TextInputAction.next,
                              autofillHints: const [
                                AutofillHints.email,
                              ],
                            ),

                            const SizedBox(height: 22),

                            // CONTRASEÑA.
                            campoTexto(
                              titulo: 'Contraseña',
                              hint: 'Ingresa tu contraseña',
                              icono: Icons.lock_outline_rounded,
                              controller: passwordController,
                              password: ocultarPassword,
                              accion: TextInputAction.done,
                              autofillHints: const [
                                AutofillHints.password,
                              ],
                              onSubmitted: () {
                                if (!cargando) iniciarSesion();
                              },
                              sufijo: IconButton(
                                onPressed: () {
                                  setState(() {
                                    ocultarPassword = !ocultarPassword;
                                  });
                                },
                                icon: Icon(
                                  ocultarPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.grey,
                                ),
                              ),
                            ),

                            // RECUPERAR CONTRASEÑA.
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: enviandoRecuperacion
                                    ? null
                                    : recuperarPassword,
                                child: Text(
                                  enviandoRecuperacion
                                      ? 'Enviando correo...'
                                      : '¿Olvidaste tu contraseña?',
                                  style: const TextStyle(
                                    color: verdeTextoLogin,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // BOTÓN INICIAR SESIÓN.
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: cargando
                                    ? null
                                    : iniciarSesion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: verdeBotonLogin,
                                  foregroundColor: textoLogin,
                                  disabledBackgroundColor:
                                      verdeBotonLogin.withValues(
                                    alpha: 0.5,
                                  ),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                ),
                                child: cargando
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: textoLogin,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Iniciar sesión',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 25),

                            // DIVISOR.
                            const Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: Color(0xFFE1EAE4),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Text(
                                    'O',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: Color(0xFFE1EAE4),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),

                            // BOTÓN CREAR CUENTA.
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/register',
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: verdeOscuroLogin,
                                  side: const BorderSide(
                                    color: verdeTextoLogin,
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.person_add_alt_1_rounded),
                                    SizedBox(width: 9),
                                    Text(
                                      'Crear una cuenta',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // MENSAJE INFERIOR.
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.eco_rounded,
                            color: verdeOscuroLogin,
                            size: 17,
                          ),
                          SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              'Compra local, consume responsablemente.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF71877B),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
