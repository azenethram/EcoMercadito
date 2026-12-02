
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// COLORES DEL PERFIL
const Color verdePerfil = Color(0xFF16865B);
const Color verdeOscuroPerfil = Color(0xFF10543D);
const Color verdeClaroPerfil = Color(0xFFC5FBEF);
const Color fondoPerfil = Color(0xFFF2F9F5);
const Color textoPerfil = Color(0xFF263746);
const Color grisPerfil = Color(0xFF82908A);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  final TextEditingController nombreController =
      TextEditingController();

  final TextEditingController telefonoController =
      TextEditingController();

  bool guardando = false;
  bool eliminando = false;

  late Future<Map<String, dynamic>?> perfilFuture;

  @override
  void initState() {
    super.initState();
    perfilFuture = obtenerPerfil();
  }

  // =====================================================
  // OBTENER LOS DATOS DEL USUARIO AUTENTICADO.
  // =====================================================
  Future<Map<String, dynamic>?> obtenerPerfil() async {
    final usuarioAuth = supabase.auth.currentUser;

    if (usuarioAuth == null) {
      throw Exception('No hay una sesión iniciada.');
    }

    final perfil = await supabase
        .from('usuarios')
        .select()
        .eq('auth_uid', usuarioAuth.id)
        .maybeSingle();

    return perfil;
  }

  // =====================================================
  // EDITAR LOS DATOS PERSONALES DEL USUARIO.
  // =====================================================
  Future<void> editarPerfil(
      Map<String, dynamic> perfil) async {
    nombreController.text =
        perfil['nombre']?.toString() ?? '';

    // CORREGIDO: EL NOMBRE DE LA COLUMNA ES telefono.
    telefonoController.text =
        perfil['telefono']?.toString() ?? '';

    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Row(
            children: [
              Icon(Icons.edit_outlined, color: verdePerfil),
              SizedBox(width: 10),
              Text(
                'Editar perfil',
                style: TextStyle(
                  color: verdeOscuroPerfil,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  textCapitalization:
                      TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Nombre completo',
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: verdePerfil,
                    ),
                    filled: true,
                    fillColor: fondoPerfil,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: telefonoController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Teléfono',
                    prefixIcon: const Icon(
                      Icons.phone_outlined,
                      color: verdePerfil,
                    ),
                    filled: true,
                    fillColor: fondoPerfil,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: grisPerfil),
              ),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: verdePerfil,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (resultado != true) return;

    final nombre = nombreController.text.trim();
    final telefono = telefonoController.text.trim();

    // VALIDAR EL NOMBRE.
    if (nombre.isEmpty) {
      mensaje('El nombre no puede estar vacío.');
      return;
    }

    final usuarioAuth = supabase.auth.currentUser;

    if (usuarioAuth == null) {
      mensaje('No hay una sesión iniciada.');
      return;
    }

    setState(() {
      guardando = true;
    });

    try {
      // ACTUALIZAR LOS DATOS EN SUPABASE.
      // IMPORTANTE: LA COLUMNA SE LLAMA telefono.
      await supabase
          .from('usuarios')
          .update({
        'nombre': nombre,
        'telefono': telefono.isEmpty ? null : telefono,
      }).eq('auth_uid', usuarioAuth.id);

      if (!mounted) return;

      // RECARGAR EL PERFIL ACTUALIZADO.
      setState(() {
        perfilFuture = obtenerPerfil();
      });

      mensaje('Perfil actualizado correctamente.');
    } catch (e) {
      if (!mounted) return;
      mensaje('No se pudo actualizar el perfil: $e');
    } finally {
      if (mounted) {
        setState(() {
          guardando = false;
        });
      }
    }
  }

  // =====================================================
  // ELIMINAR DEFINITIVAMENTE LA CUENTA.
  // =====================================================
  Future<void> eliminarCuenta() async {
    final usuarioAuth = supabase.auth.currentUser;

    if (usuarioAuth == null) {
      mensaje('No hay una sesión iniciada.');
      return;
    }

    // SOLICITAR CONFIRMACIÓN.
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Eliminar mi cuenta',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            '¿Estás segura de que deseas eliminar tu cuenta '
            'de EcoMercadito?\n\n'
            'Esta acción es permanente y perderás el acceso '
            'a tu cuenta.',
            style: TextStyle(
              color: textoPerfil,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(color: grisPerfil),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Eliminar definitivamente',
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    setState(() {
      eliminando = true;
    });

    try {
      // LLAMAR A LA FUNCIÓN CREADA EN SUPABASE.
      await supabase.rpc('eliminar_mi_cuenta');

      // CERRAR LA SESIÓN LOCAL.
      await supabase.auth.signOut();

      if (!mounted) return;

      // REGRESAR AL LOGIN.
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      mensaje('No se pudo eliminar la cuenta: $e');

      setState(() {
        eliminando = false;
      });
    }
  }

  // =====================================================
  // CERRAR SESIÓN.
  // =====================================================
  Future<void> cerrarSesion() async {
    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      mensaje('No se pudo cerrar sesión: $e');
    }
  }

  // =====================================================
  // MOSTRAR MENSAJES.
  // =====================================================
  void mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
        backgroundColor: verdeOscuroPerfil,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // =====================================================
  // TARJETA DE INFORMACIÓN.
  // =====================================================
  Widget _opcion(
    IconData icono,
    String titulo,
    String subtitulo, {
    VoidCallback? accion,
    bool habilitada = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE5EFE8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 6,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: verdeClaroPerfil,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icono,
            color: verdePerfil,
            size: 22,
          ),
        ),
        title: Text(
          titulo,
          style: const TextStyle(
            color: textoPerfil,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitulo,
          style: const TextStyle(
            color: grisPerfil,
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          habilitada
              ? Icons.chevron_right_rounded
              : Icons.lock_outline_rounded,
          color: grisPerfil,
        ),
        onTap: habilitada ? accion : null,
      ),
    );
  }

  // =====================================================
  // ENCABEZADO DEL PERFIL.
  // =====================================================
  Widget _encabezado(
    String nombre,
    String correo,
    Map<String, dynamic> perfil,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            verdeOscuroPerfil,
            verdePerfil,
            Color(0xFF38A879),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: verdePerfil.withValues(alpha: 0.18),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 2,
              ),
            ),
            child: const CircleAvatar(
              radius: 43,
              backgroundColor: Color(0xFFE2F5E9),
              child: Icon(
                Icons.person_rounded,
                size: 53,
                color: verdeOscuroPerfil,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            correo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton.icon(
              onPressed: guardando || eliminando
                  ? null
                  : () => editarPerfil(perfil),
              icon: const Icon(
                Icons.edit_outlined,
                size: 18,
              ),
              label: Text(
                guardando
                    ? 'Guardando...'
                    : 'Editar mi perfil',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: verdeOscuroPerfil,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // TÍTULO DE SECCIÓN.
  // =====================================================
  Widget _tituloSeccion(
    String titulo,
    String subtitulo,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 23,
        bottom: 13,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: verdeOscuroPerfil,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitulo,
            style: const TextStyle(
              fontSize: 12,
              color: grisPerfil,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    telefonoController.dispose();
    super.dispose();
  }

  // =====================================================
  // CONSTRUCCIÓN DE LA PANTALLA.
  // =====================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoPerfil,

      // BARRA SUPERIOR.
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FCF9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.person_rounded,
              color: verdePerfil,
              size: 25,
            ),
            SizedBox(width: 9),
            Text(
              'Mi perfil',
              style: TextStyle(
                color: textoPerfil,
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
          ],
        ),
      ),

      // CONSULTAR INFORMACIÓN DEL PERFIL.
      body: FutureBuilder<Map<String, dynamic>?>(
        future: perfilFuture,
        builder: (context, snapshot) {
          // ESTADO DE CARGA.
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: verdePerfil,
              ),
            );
          }

          // MANEJO DE ERRORES.
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.red,
                      size: 55,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No se pudo cargar el perfil',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textoPerfil,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: grisPerfil,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          perfilFuture = obtenerPerfil();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdePerfil,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final perfil = snapshot.data;

          // COMPROBAR SI EXISTE EL PERFIL.
          if (perfil == null) {
            return const Center(
              child: Text(
                'No se encontró el perfil del usuario.',
                style: TextStyle(color: textoPerfil),
              ),
            );
          }

          final nombre =
              perfil['nombre'] ?? 'Usuario';

          final correo = perfil['correo'] ??
              supabase.auth.currentUser?.email ??
              'Sin correo';

          // CORREGIDO: COLUMNA telefono SIN ACENTO.
          final telefono =
              perfil['telefono'] ?? 'No registrado';

          return Stack(
            children: [
              // FONDO DECORATIVO.
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: FondoPerfilPainter(),
                  ),
                ),
              ),

              ListView(
                padding: const EdgeInsets.fromLTRB(
                  17, 17, 17, 30,
                ),
                children: [
                  // TARJETA PRINCIPAL.
                  _encabezado(
                    nombre.toString(),
                    correo.toString(),
                    perfil,
                  ),

                  // INFORMACIÓN DE LA CUENTA.
                  _tituloSeccion(
                    'Mi cuenta',
                    'Información personal de tu cuenta',
                  ),

                  _opcion(
                    Icons.person_outline_rounded,
                    'Nombre completo',
                    nombre.toString(),
                  ),

                  _opcion(
                    Icons.email_outlined,
                    'Correo electrónico',
                    correo.toString(),
                  ),

                  _opcion(
                    Icons.phone_outlined,
                    'Teléfono',
                    telefono.toString(),
                  ),

                  _opcion(
                    Icons.shopping_bag_outlined,
                    'Mis compras',
                    'Consulta el historial de tus pedidos',
                    accion: () {
                      Navigator.pushNamed(
                        context,
                        '/orders',
                      );
                    },
                  ),

                  // PREFERENCIAS.
                  _tituloSeccion(
                    'Preferencias',
                    'Opciones de tu experiencia en EcoMercadito',
                  ),

                  _opcion(
                    Icons.location_on_outlined,
                    'Direcciones',
                    'Administración de direcciones',
                    habilitada: false,
                  ),

                  _opcion(
                    Icons.notifications_outlined,
                    'Notificaciones',
                    'Avisos y novedades',
                    habilitada: false,
                  ),

                  _opcion(
                    Icons.payment_outlined,
                    'Métodos de pago',
                    'Opciones de pago',
                    habilitada: false,
                  ),

                  const SizedBox(height: 20),

                  // ELIMINAR CUENTA.
                  SizedBox(
                    height: 53,
                    child: OutlinedButton.icon(
                      onPressed: guardando || eliminando
                          ? null
                          : eliminarCuenta,
                      icon: eliminando
                          ? const SizedBox(
                              height: 19,
                              width: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.red,
                              ),
                            )
                          : const Icon(
                              Icons.delete_forever_outlined,
                              color: Colors.red,
                            ),
                      label: Text(
                        eliminando
                            ? 'Eliminando cuenta...'
                            : 'Eliminar mi cuenta definitivamente',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFFFFBABA),
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // CERRAR SESIÓN.
                  SizedBox(
                    height: 53,
                    child: OutlinedButton.icon(
                      onPressed: guardando || eliminando
                          ? null
                          : cerrarSesion,
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.red,
                      ),
                      label: const Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFFFFBABA),
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 27),

                  const Icon(
                    Icons.eco_rounded,
                    color: verdePerfil,
                    size: 30,
                  ),

                  const SizedBox(height: 7),

                  const Center(
                    child: Text(
                      'EcoMercadito',
                      style: TextStyle(
                        color: verdeOscuroPerfil,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Center(
                    child: Text(
                      'Compra cerca, apoya lo local. 💚',
                      style: TextStyle(
                        color: grisPerfil,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),

      // NAVEGACIÓN INFERIOR.
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFFAFDFB),
        indicatorColor: const Color(0xFFCDEEDB),
        elevation: 3,
        selectedIndex: 3,
        onDestinationSelected: (index) {
          final rutas = [
            '/home',
            '/stores',
            '/orders',
            '/profile',
          ];

          if (index != 3) {
            Navigator.pushReplacementNamed(
              context,
              rutas[index],
            );
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store_rounded),
            label: 'Tiendas',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// =====================================================
// FONDO DECORATIVO.
// =====================================================
class FondoPerfilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFBDEBD0)
          .withValues(alpha: 0.20);

    final onda = Path()
      ..moveTo(0, size.height * 0.18)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.10,
        size.width,
        size.height * 0.20,
      )
      ..lineTo(
        size.width,
        size.height * 0.32,
      )
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.25,
        0,
        size.height * 0.36,
      )
      ..close();

    canvas.drawPath(onda, pintura);
  }

  @override
  bool shouldRepaint(
      covariant CustomPainter oldDelegate) {
    return false;
  }
}
