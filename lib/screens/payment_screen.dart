
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Colores principales de EcoMercadito.
const Color verdePago = Color(0xFFC5FBEF);
const Color verdeBotonPago = Color(0xFF40E8B5);
const Color textoPago = Color(0xFF263746);

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final supabase = Supabase.instance.client;

  double subtotal = 0.0;
  bool argumentosCargados = false;

  // Métodos obtenidos desde Supabase.
  List<Map<String, dynamic>> metodos = [];

  // Método seleccionado.
  Map<String, dynamic>? metodoSeleccionado;

  bool cargando = true;
  bool continuando = false;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarMetodos();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!argumentosCargados) {
      final argumento = ModalRoute.of(context)?.settings.arguments;

      if (argumento is num) {
        subtotal = argumento.toDouble();
      } else if (argumento is Map) {
        subtotal =
            double.tryParse(argumento['subtotal'].toString()) ?? 0.0;
      }

      argumentosCargados = true;
    }
  }

  // Consulta los métodos de pago registrados en Supabase.
  Future<void> cargarMetodos() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final respuesta = await supabase
          .from('metodos_pago')
          .select();

      final lista =
          List<Map<String, dynamic>>.from(respuesta);

      if (!mounted) return;

      setState(() {
        metodos = lista;

        // Selecciona automáticamente el primer método disponible.
        if (metodos.isNotEmpty) {
          metodoSeleccionado = metodos.first;
        } else {
          metodoSeleccionado = null;
        }

        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        cargando = false;
      });
    }
  }

  // Obtiene el nombre del método de pago.
  String obtenerNombre(Map<String, dynamic> metodo) {
    return (metodo['nombre'] ??
            metodo['metodo'] ??
            metodo['tipo'] ??
            metodo['descripcion'] ??
            'Método de pago')
        .toString();
  }

  // Selecciona un icono según el método.
  IconData obtenerIcono(String nombre) {
    final texto = nombre.toLowerCase();

    if (texto.contains('tarjeta') ||
        texto.contains('crédito') ||
        texto.contains('debito')) {
      return Icons.credit_card;
    }

    if (texto.contains('paypal') ||
        texto.contains('billetera')) {
      return Icons.account_balance_wallet;
    }

    if (texto.contains('efectivo')) {
      return Icons.money;
    }

    return Icons.payment;
  }

  // Continúa a la pantalla de confirmación.
 
Future<void> continuar() async {
  if (metodoSeleccionado == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Selecciona un método de pago.'),
      ),
    );
    return;
  }

  final metodoId = metodoSeleccionado!['id'];

  if (metodoId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'El método seleccionado no tiene un identificador.',
        ),
      ),
    );
    return;
  }

  setState(() {
    continuando = true;
  });

  await Navigator.pushNamed(
    context,
    '/addresses',
    arguments: {
      'metodo': obtenerNombre(metodoSeleccionado!),
      'metodoId': metodoId,
      'subtotal': subtotal,
    },
  );

  if (!mounted) return;

  setState(() {
    continuando = false;
  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: verdePago,

      appBar: AppBar(
        backgroundColor: verdePago,
        elevation: 0,
        title: const Text(
          'Método de pago',
          style: TextStyle(
            color: textoPago,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: textoPago,
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecciona cómo deseas pagar',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textoPago,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Elige el método de pago que prefieras '
                'para completar tu compra.',
                style: TextStyle(
                  fontSize: 15,
                  color: textoPago,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              // Resumen de compra.
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resumen de compra',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textoPago,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text(
                            '\$${subtotal.toStringAsFixed(2)}',
                          ),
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
                            'Total',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '\$${subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFF16865B),
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Métodos disponibles',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: textoPago,
                ),
              ),

              const SizedBox(height: 15),

              // Indicador de carga.
              if (cargando)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(),
                  ),
                )

              // Mensaje de error.
              else if (error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 35,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No se pudieron cargar los métodos de pago.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: cargarMetodos,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )

              // Cuando no existen métodos registrados.
              else if (metodos.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'No hay métodos de pago registrados.',
                    textAlign: TextAlign.center,
                  ),
                )

              // Métodos consultados desde Supabase.
              else
                RadioGroup<int>(
                  groupValue: metodoSeleccionado == null
                      ? null
                      : metodos.indexOf(metodoSeleccionado!),
                  onChanged: (indice) {
                    if (indice != null) {
                      setState(() {
                        metodoSeleccionado = metodos[indice];
                      });
                    }
                  },
                  child: Column(
                    children: List.generate(metodos.length, (indice) {
                      final metodo = metodos[indice];
                      final nombre = obtenerNombre(metodo);

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: RadioListTile<int>(
                          value: indice,
                          activeColor: const Color(0xFF16865B),
                          title: Text(
                            nombre,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: textoPago,
                            ),
                          ),
                          secondary: Icon(
                            obtenerIcono(nombre),
                            color: const Color(0xFF16865B),
                            size: 28,
                          ),
                        ),
                      );
                    }),
                  ),
                ),

              const SizedBox(height: 25),

              // Botón continuar.
              SizedBox(
                width: double.infinity,
                height: 53,
                child: FilledButton(
                  onPressed: cargando ||
                          error != null ||
                          metodos.isEmpty ||
                          continuando
                      ? null
                      : continuar,
                  style: FilledButton.styleFrom(
                    backgroundColor: verdeBotonPago,
                    foregroundColor: textoPago,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Continuar',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Center(
                child: Text(
                  'Los pagos electrónicos no se procesan en esta versión.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: textoPago,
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
