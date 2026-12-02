
import 'package:flutter/material.dart';

import '../models/shop_data.dart';
import '../services/cart_service.dart';

const Color verdePrincipal = Color(0xFF16865B);
const Color verdeOscuro = Color(0xFF10543D);
const Color verdeClaro = Color(0xFFE4F8EF);
const Color fondo = Color(0xFFF5F9F6);

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final CartService cartService = CartService();

  int cantidad = 1;
  bool agregando = false;

  Future<void> agregarAlCarrito() async {
    if (widget.product.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este producto no tiene un ID válido.'),
        ),
      );
      return;
    }

    setState(() => agregando = true);

    try {
      await cartService.agregarProducto(
        widget.product.id!,
        cantidad,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$cantidad ${widget.product.name} agregado(s) al carrito.',
          ),
          backgroundColor: verdePrincipal,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Ver carrito',
            textColor: Colors.white,
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo agregar el producto: $error'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => agregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text(
          'Detalle del producto',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: verdeOscuro,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: verdeOscuro,
        elevation: 0,
        centerTitle: false,
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 25),
        children: [
          // IMAGEN DEL PRODUCTO
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: verdeClaro,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: verdeOscuro.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: widget.product.imageUrl != null &&
                      widget.product.imageUrl!.isNotEmpty
                  ? Image.network(
                      widget.product.imageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _imagenAlternativa();
                      },
                    )
                  : _imagenAlternativa(),
            ),
          ),

          const SizedBox(height: 22),

          // INFORMACIÓN PRINCIPAL
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: verdeOscuro,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: verdeClaro,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: verdePrincipal,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.product.shop,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                const Divider(color: Color(0xFFEDF2EE)),

                const SizedBox(height: 12),

                const Text(
                  'Precio',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  widget.product.price,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: verdePrincipal,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // DESCRIPCIÓN
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.description_outlined,
                      color: verdePrincipal,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Descripción del producto',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: verdeOscuro,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  widget.product.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // CANTIDAD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Seleccionar cantidad',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: verdeOscuro,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    _botonCantidad(
                      icono: Icons.remove_rounded,
                      habilitado: cantidad > 1,
                      accion: () {
                        setState(() => cantidad--);
                      },
                    ),

                    Container(
                      width: 65,
                      alignment: Alignment.center,
                      child: Text(
                        '$cantidad',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: verdeOscuro,
                        ),
                      ),
                    ),

                    _botonCantidad(
                      icono: Icons.add_rounded,
                      habilitado: true,
                      accion: () {
                        setState(() => cantidad++);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'Apoya los comercios de tu comunidad 💚',
              style: TextStyle(
                color: Colors.black45,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),

      // BOTÓN INFERIOR
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: agregando ? null : agregarAlCarrito,
              style: FilledButton.styleFrom(
                backgroundColor: verdePrincipal,
                disabledBackgroundColor:
                    verdePrincipal.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              icon: agregando
                  ? const SizedBox(
                      width: 21,
                      height: 21,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.shopping_cart_rounded,
                      color: Colors.white,
                    ),
              label: Text(
                agregando ? 'Agregando...' : 'Agregar al carrito',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _imagenAlternativa() {
    return Center(
      child: Text(
        widget.product.emoji,
        style: const TextStyle(fontSize: 100),
      ),
    );
  }

  Widget _botonCantidad({
    required IconData icono,
    required bool habilitado,
    required VoidCallback accion,
  }) {
    return Material(
      color: habilitado ? verdeClaro : const Color(0xFFF0F2F0),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: habilitado ? accion : null,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 45,
          height: 45,
          child: Icon(
            icono,
            color: habilitado ? verdePrincipal : Colors.grey,
            size: 23,
          ),
        ),
      ),
    );
  }
}
