
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/cart_service.dart';

const Color verdeConfirmar = Color(0xFFC5FBEF);
const Color verdeBotonConfirmar = Color(0xFF40E8B5);
const Color textoConfirmar = Color(0xFF263746);

class ConfirmOrderScreen extends StatefulWidget {
  const ConfirmOrderScreen({super.key});

  @override
  State<ConfirmOrderScreen> createState() =>
      _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> {
  final supabase = Supabase.instance.client;
  final CartService cartService = CartService();

  Map<String, dynamic> datos = {};
  List<Map<String, dynamic>> productos = [];

  bool cargando = true;
  bool guardando = false;
  bool argumentosCargados = false;
  String? error;

  double get subtotal {
    return productos.fold(0.0, (total, detalle) {
      final producto =
          detalle['productos'] as Map<String, dynamic>;

      final precio =
          (producto['precio'] as num).toDouble();

      final cantidad = detalle['cantidad'] as int;

      return total + (precio * cantidad);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!argumentosCargados) {
      final argumentos =
          ModalRoute.of(context)?.settings.arguments;

      if (argumentos is Map) {
        datos = Map<String, dynamic>.from(argumentos);
      }

      argumentosCargados = true;
      cargarProductos();
    }
  }

  Future<void> cargarProductos() async {
    try {
      final respuesta =
          await cartService.obtenerProductos();

      if (!mounted) return;

      setState(() {
        productos = respuesta;
        cargando = false;

        if (productos.isEmpty) {
          error = 'Tu carrito está vacío.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        cargando = false;
      });
    }
  }

  String dinero(double cantidad) {
    return '\$${cantidad.toStringAsFixed(2)}';
  }

  String obtenerDireccion() {
    return (datos['direccionCompleta'] ??
            'Calle Hidalgo 15, Pachuca, Hidalgo')
        .toString();
  }

  Future<void> confirmarPedido() async {
    if (guardando) return;

    // La dirección es de demostración.
    // Solo necesitamos validar el método de pago.
    if (datos['metodoId'] == null ||
        obtenerDireccion().trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Faltan datos de entrega o el método de pago.',
          ),
        ),
      );
      return;
    }

    if (productos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay productos para comprar.'),
        ),
      );
      return;
    }

    setState(() {
      guardando = true;
      error = null;
    });

    int? pedidoId;

    try {
      final usuarioId =
          await cartService.obtenerUsuarioId();

      final carritoId =
          await cartService.obtenerCarritoId();

      final metodoId =
          int.parse(datos['metodoId'].toString());

      final total = subtotal;

      // Registra el pedido con dirección de demostración.
      final pedido = await supabase
          .from('pedidos')
          .insert({
            'usuario_id': usuarioId,
            'direccion_id': null,
            'metodo_pago_id': metodoId,
            'direccion_entrega': obtenerDireccion(),
            'subtotal': total,
            'costo_envio': 0,
            'total': total,
            'estado': 'pendiente',
          })
          .select('id')
          .single();

      pedidoId = int.parse(pedido['id'].toString());

      // Prepara los detalles de los productos.
      final detalles = productos.map((detalle) {
        final producto =
            detalle['productos'] as Map<String, dynamic>;

        final precio =
            (producto['precio'] as num).toDouble();

        final cantidad = detalle['cantidad'] as int;

        return {
          'pedido_id': pedidoId,
          'producto_id': producto['id'],
          'nombre_producto': producto['nombre'],
          'precio_unitario': precio,
          'cantidad': cantidad,
          'subtotal': precio * cantidad,
        };
      }).toList();

      // Guarda todos los productos del pedido.
      await supabase
          .from('detalle_pedido')
          .insert(detalles);

      // Vacía el carrito después de guardar el pedido.
      await supabase
          .from('detalle_carrito')
          .delete()
          .eq('carrito_id', carritoId);

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('¡Pedido registrado!'),
            content: Text(
              'Tu pedido #$pedidoId se guardó correctamente.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                },
                child: const Text('Aceptar'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Si falla el registro de los detalles,
      // intenta retirar el pedido incompleto.
      if (pedidoId != null) {
        try {
          await supabase
              .from('detalle_pedido')
              .delete()
              .eq('pedido_id', pedidoId);

          await supabase
              .from('pedidos')
              .delete()
              .eq('id', pedidoId);
        } catch (_) {
          // Se conserva el error original.
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo registrar el pedido: $e',
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final metodoPago =
        (datos['metodo'] ?? 'No seleccionado').toString();

    final direccionNombre =
        (datos['direccionNombre'] ?? 'Casa de demostración')
            .toString();

    final direccion = obtenerDireccion();

    return Scaffold(
      backgroundColor: verdeConfirmar,
      appBar: AppBar(
        backgroundColor: verdeConfirmar,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: textoConfirmar,
        ),
        title: const Text(
          'Confirmar pedido',
          style: TextStyle(
            color: textoConfirmar,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: cargando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      error!,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '¡Ya casi terminamos!',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: textoConfirmar,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Revisa los datos de tu compra antes de confirmar.',
                          style: TextStyle(
                            fontSize: 15,
                            color: textoConfirmar,
                          ),
                        ),
                        const SizedBox(height: 25),

                        // DIRECCIÓN.
                        Card(
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      color: Color(0xFF16865B),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Dirección de entrega',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                        color: textoConfirmar,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  direccionNombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(direccion),
                                if ((datos['referencia'] ?? '')
                                    .toString()
                                    .isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    'Referencia: ${datos['referencia']}',
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // PRODUCTOS REALES.
                        Card(
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Productos',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: textoConfirmar,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ...productos.map((detalle) {
                                  final producto =
                                      detalle['productos']
                                          as Map<String, dynamic>;

                                  final nombre =
                                      producto['nombre'].toString();

                                  final precio =
                                      (producto['precio'] as num)
                                          .toDouble();

                                  final cantidad =
                                      detalle['cantidad'] as int;

                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(
                                      bottom: 16,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                nombre,
                                                style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                '$cantidad x ${dinero(precio)}',
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          dinero(precio * cantidad),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // RESUMEN.
                        Card(
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              children: [
                                const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Resumen del pedido',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Método de pago'),
                                    Flexible(
                                      child: Text(
                                        metodoPago,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Subtotal'),
                                    Text(dinero(subtotal)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Envío'),
                                    Text('Gratis'),
                                  ],
                                ),
                                const Divider(height: 25),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total a pagar',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    Text(
                                      dinero(subtotal),
                                      style: const TextStyle(
                                        color: Color(0xFF16865B),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 21,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // CONFIRMAR.
                        SizedBox(
                          width: double.infinity,
                          height: 53,
                          child: FilledButton(
                            onPressed:
                                guardando ? null : confirmarPedido,
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  verdeBotonConfirmar,
                              foregroundColor: textoConfirmar,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                            ),
                            child: guardando
                                ? const SizedBox(
                                    height: 23,
                                    width: 23,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Confirmar pedido',
                                    style: TextStyle(fontSize: 18),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 15),
                        const Center(
                          child: Text(
                            'Compra cerca, apoya lo local.',
                            style: TextStyle(
                              fontSize: 13,
                              color: textoConfirmar,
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
