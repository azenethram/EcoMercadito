
import 'package:supabase_flutter/supabase_flutter.dart';

// Servicio que administra el carrito de cada usuario.
class CartService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Obtiene el ID del perfil vinculado al usuario autenticado.
  Future<String> obtenerUsuarioId() async {
    final usuarioAuth = supabase.auth.currentUser;

    if (usuarioAuth == null) {
      throw Exception('Debes iniciar sesión para usar el carrito.');
    }

    final perfil = await supabase
        .from('usuarios')
        .select('id')
        .eq('auth_uid', usuarioAuth.id)
        .maybeSingle();

    if (perfil == null) {
      throw Exception('No se encontró el perfil del usuario.');
    }

    return perfil['id'].toString();
  }

  // Busca el carrito activo o crea uno si todavía no existe.
  Future<int> obtenerCarritoId() async {
    final usuarioId = await obtenerUsuarioId();

    final carritoExistente = await supabase
        .from('carritos')
        .select('id')
        .eq('usuario_id', usuarioId)
        .eq('estado', 'activo')
        .maybeSingle();

    if (carritoExistente != null) {
      return carritoExistente['id'] as int;
    }

    final nuevoCarrito = await supabase
        .from('carritos')
        .insert({
          'usuario_id': usuarioId,
          'estado': 'activo',
        })
        .select('id')
        .single();

    return nuevoCarrito['id'] as int;
  }

  // Agrega un producto o incrementa su cantidad.
  Future<void> agregarProducto(int productoId, int cantidad) async {
    final carritoId = await obtenerCarritoId();

    final existente = await supabase
        .from('detalle_carrito')
        .select('id,cantidad')
        .eq('carrito_id', carritoId)
        .eq('producto_id', productoId)
        .maybeSingle();

    if (existente != null) {
      final cantidadActual = existente['cantidad'] as int;

      await supabase
          .from('detalle_carrito')
          .update({
            'cantidad': cantidadActual + cantidad,
          })
          .eq('id', existente['id']);
    } else {
      await supabase.from('detalle_carrito').insert({
        'carrito_id': carritoId,
        'producto_id': productoId,
        'cantidad': cantidad,
      });
    }
  }

  // Consulta los productos del carrito con sus tiendas.
  Future<List<Map<String, dynamic>>> obtenerProductos() async {
    final usuarioAuth = supabase.auth.currentUser;

    if (usuarioAuth == null) {
      throw Exception('Debes iniciar sesión.');
    }

    final usuarioId = await obtenerUsuarioId();

    final carrito = await supabase
        .from('carritos')
        .select('id')
        .eq('usuario_id', usuarioId)
        .eq('estado', 'activo')
        .maybeSingle();

    if (carrito == null) {
      return [];
    }

    final respuesta = await supabase
        .from('detalle_carrito')
        .select('''
          id,
          cantidad,
          productos (
            id,
            nombre,
            precio,
            imagen_url,
            tiendas (
              nombre
            )
          )
        ''')
        .eq('carrito_id', carrito['id']);

    return List<Map<String, dynamic>>.from(respuesta);
  }

  // Actualiza la cantidad de un producto.
  Future<void> cambiarCantidad(int detalleId, int cantidad) async {
    if (cantidad <= 0) {
      await eliminarProducto(detalleId);
      return;
    }

    await supabase
        .from('detalle_carrito')
        .update({'cantidad': cantidad})
        .eq('id', detalleId);
  }

  // Elimina un producto del carrito.
  Future<void> eliminarProducto(int detalleId) async {
    await supabase
        .from('detalle_carrito')
        .delete()
        .eq('id', detalleId);
  }
}
