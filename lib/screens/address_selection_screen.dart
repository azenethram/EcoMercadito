
import 'package:flutter/material.dart';

const Color verdeDireccion = Color(0xFFC5FBEF);
const Color verdeBotonDireccion = Color(0xFF40E8B5);
const Color textoDireccion = Color(0xFF263746);

class AddressSelectionScreen extends StatelessWidget {
  const AddressSelectionScreen({super.key});

  final String nombreDireccion = 'Casa de demostración';
  final String direccion = 'Calle Hidalgo 15';
  final String ciudad = 'Pachuca';
  final String estado = 'Hidalgo';
  final String referencia = 'Frente al parque';

  void continuar(BuildContext context) {
    final argumentos = ModalRoute.of(context)?.settings.arguments;

    final datos = argumentos is Map
        ? Map<String, dynamic>.from(argumentos)
        : <String, dynamic>{};

    datos['direccionId'] = null;
    datos['direccionNombre'] = nombreDireccion;
    datos['direccionCompleta'] = '$direccion, $ciudad, $estado';
    datos['referencia'] = referencia;

    Navigator.pushNamed(
      context,
      '/confirm-order',
      arguments: datos,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: verdeDireccion,
      appBar: AppBar(
        backgroundColor: verdeDireccion,
        elevation: 0,
        iconTheme: const IconThemeData(color: textoDireccion),
        title: const Text(
          'Dirección de entrega',
          style: TextStyle(
            color: textoDireccion,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    '¿Dónde deseas recibir tu pedido?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textoDireccion,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Esta es la dirección de entrega de demostración.',
                    style: TextStyle(
                      fontSize: 15,
                      color: textoDireccion,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(
                        color: Color(0xFF16865B),
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.home,
                                color: Color(0xFF16865B),
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  nombreDireccion,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: textoDireccion,
                                  ),
                                ),
                              ),
                              const Chip(
                                label: Text(
                                  'Principal',
                                  style: TextStyle(fontSize: 11),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            direccion,
                            style: const TextStyle(
                              fontSize: 15,
                              color: textoDireccion,
                            ),
                          ),
                          Text(
                            '$ciudad, $estado',
                            style: const TextStyle(
                              fontSize: 15,
                              color: textoDireccion,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Referencia: $referencia',
                            style: const TextStyle(
                              fontSize: 14,
                              color: textoDireccion,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 53,
                child: FilledButton(
                  onPressed: () => continuar(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: verdeBotonDireccion,
                    foregroundColor: textoDireccion,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text(
                    'Continuar',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
