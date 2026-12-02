
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color verde = Color(0xFF15966B);
const Color verdeOscuro = Color(0xFF075B43);
const Color verdeClaro = Color(0xFFE1F7EC);
const Color fondo = Color(0xFFF0F8F4);
const Color texto = Color(0xFF263746);
const Color gris = Color(0xFF82908A);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController correoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmarController = TextEditingController();

  bool ocultarPassword = true;
  bool ocultarConfirmacion = true;
  bool aceptaTerminos = false;
  bool cargando = false;

  Future<void> registrarUsuario() async {
    final nombre = nombreController.text.trim();
    final correo = correoController.text.trim();
    final password = passwordController.text;
    final confirmar = confirmarController.text;

    if (nombre.isEmpty ||
        correo.isEmpty ||
        password.isEmpty ||
        confirmar.isEmpty) {
      mostrarMensaje('Completa todos los campos.');
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      mostrarMensaje('Ingresa un correo electrónico válido.');
      return;
    }

    if (password.length < 8) {
      mostrarMensaje('La contraseña debe tener mínimo 8 caracteres.');
      return;
    }

    if (password != confirmar) {
      mostrarMensaje('Las contraseñas no coinciden.');
      return;
    }

    if (!aceptaTerminos) {
      mostrarMensaje('Debes aceptar los términos y condiciones.');
      return;
    }

    setState(() => cargando = true);

    try {
      final respuesta = await Supabase.instance.client.auth.signUp(
        email: correo,
        password: password,
        data: {
          'nombre': nombre,
        },
      );

      if (!mounted) return;

      if (respuesta.user != null) {
        mostrarMensaje(
          respuesta.session == null
              ? 'Cuenta creada. Revisa tu correo para confirmar el registro.'
              : '¡Cuenta creada correctamente! Ya puedes iniciar sesión.',
        );

        Navigator.pop(context);
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      mostrarMensaje(error.message);
    } catch (_) {
      if (!mounted) return;
      mostrarMensaje('Ocurrió un error al registrar la cuenta.');
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        backgroundColor: verdeOscuro,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget crearCampo({
    required String etiqueta,
    required String ayuda,
    required IconData icono,
    required TextEditingController controller,
    bool password = false,
    bool ocultar = false,
    VoidCallback? cambiarVisibilidad,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            color: texto,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          obscureText: password && ocultar,
          keyboardType: password
              ? TextInputType.visiblePassword
              : etiqueta == 'Correo electrónico'
                  ? TextInputType.emailAddress
                  : TextInputType.text,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: ayuda,
            prefixIcon: Icon(icono, color: verde),
            suffixIcon: password
                ? IconButton(
                    onPressed: cambiarVisibilidad,
                    icon: Icon(
                      ocultar
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: gris,
                    ),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFF7FAF8),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFE5EEE8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: verde,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    correoController.dispose();
    passwordController.dispose();
    confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: Stack(
        children: [
          Positioned(
            top: -65,
            right: -65,
            child: _circulo(210),
          ),
          Positioned(
            bottom: -90,
            left: -75,
            child: _circulo(240),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: [
                      // BOTÓN PARA REGRESAR.
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: verdeOscuro,
                            size: 27,
                          ),
                        ),
                      ),

                      // TARJETA DEL FORMULARIO.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: verdeOscuro.withValues(alpha: 0.09),
                              blurRadius: 25,
                              offset: const Offset(0, 9),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // LOGO.
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 85,
                                    height: 85,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFC8F3D9),
                                          Color(0xFFE9F8EC),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: const Icon(
                                      Icons.shopping_basket_rounded,
                                      color: verdeOscuro,
                                      size: 48,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'EcoMercadito',
                                    style: TextStyle(
                                      color: verdeOscuro,
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Compra local, apoya lo natural 🌿',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: gris,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 28),

                            const Text(
                              '¡Únete a nuestra comunidad!',
                              style: TextStyle(
                                color: texto,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Crea tu cuenta y descubre los productos '
                              'de los negocios cercanos a ti.',
                              style: TextStyle(
                                color: gris,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 25),

                            crearCampo(
                              etiqueta: 'Nombre completo',
                              ayuda: 'Ingresa tu nombre',
                              icono: Icons.person_outline_rounded,
                              controller: nombreController,
                            ),

                            const SizedBox(height: 18),

                            crearCampo(
                              etiqueta: 'Correo electrónico',
                              ayuda: 'ejemplo@correo.com',
                              icono: Icons.email_outlined,
                              controller: correoController,
                            ),

                            const SizedBox(height: 18),

                            crearCampo(
                              etiqueta: 'Contraseña',
                              ayuda: 'Mínimo 8 caracteres',
                              icono: Icons.lock_outline_rounded,
                              controller: passwordController,
                              password: true,
                              ocultar: ocultarPassword,
                              cambiarVisibilidad: () {
                                setState(() {
                                  ocultarPassword = !ocultarPassword;
                                });
                              },
                            ),

                            const SizedBox(height: 18),

                            crearCampo(
                              etiqueta: 'Confirmar contraseña',
                              ayuda: 'Repite tu contraseña',
                              icono: Icons.lock_reset_rounded,
                              controller: confirmarController,
                              password: true,
                              ocultar: ocultarConfirmacion,
                              cambiarVisibilidad: () {
                                setState(() {
                                  ocultarConfirmacion =
                                      !ocultarConfirmacion;
                                });
                              },
                            ),

                            const SizedBox(height: 15),

                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              activeColor: verde,
                              value: aceptaTerminos,
                              title: const Text(
                                'Acepto los Términos y Condiciones',
                                style: TextStyle(
                                  color: texto,
                                  fontSize: 13,
                                ),
                              ),
                              onChanged: (valor) {
                                setState(() {
                                  aceptaTerminos = valor ?? false;
                                });
                              },
                            ),

                            const SizedBox(height: 18),

                            // BOTÓN DE REGISTRO.
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed:
                                    cargando ? null : registrarUsuario,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: verde,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      verde.withValues(alpha: 0.5),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: cargando
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Crear mi cuenta',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(Icons.arrow_forward_rounded),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // REGRESAR AL LOGIN.
                            Center(
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  '¿Ya tienes una cuenta? Inicia sesión',
                                  style: TextStyle(
                                    color: verdeOscuro,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        '🍃 Compra fresco, consume local.',
                        style: TextStyle(
                          color: verdeOscuro,
                          fontSize: 12,
                        ),
                      ),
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

  Widget _circulo(double tamanio) {
    return Container(
      width: tamanio,
      height: tamanio,
      decoration: BoxDecoration(
        color: const Color(0xFFBDEBD0).withValues(alpha: 0.22),
        shape: BoxShape.circle,
      ),
    );
  }
}
