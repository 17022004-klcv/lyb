import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/insumo.dart';
import '../state/insumos_controller.dart';

class InsumosPage extends StatelessWidget {
  const InsumosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<InsumosController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Materia Prima')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioInsumo(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo insumo'),
      ),
      body: controller.cargando
          ? const Center(child: CircularProgressIndicator())
          : controller.insumos.isEmpty
          ? const Center(
              child: Text(
                'Aún no hay insumos. Agrega parafina, esencias o bases de jabón.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 84, top: 8),
              itemCount: controller.insumos.length,
              itemBuilder: (context, index) {
                final insumo = controller.insumos[index];
                return ListTile(
                  title: Text(insumo.nombre),
                  subtitle: Text('Unidad base: ${insumo.unidad}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '\$${insumo.precioUnitario.toStringAsFixed(4)} / ${insumo.unidad}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _mostrarFormularioInsumo(
                          context,
                          insumoExistente: insumo,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _mostrarFormularioInsumo(
    BuildContext context, {
    Insumo? insumoExistente,
  }) async {
    final nombreCtrl = TextEditingController(
      text: insumoExistente?.nombre ?? '',
    );
    final unidadCtrl = TextEditingController(
      text: insumoExistente?.unidad ?? 'oz',
    );
    final precioCtrl = TextEditingController(
      text: insumoExistente != null
          ? insumoExistente.precioUnitario.toString()
          : '',
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(insumoExistente == null ? 'Nuevo insumo' : 'Editar insumo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre (ej. Parafina, Base jabón)',
              ),
            ),
            TextField(
              controller: unidadCtrl,
              decoration: const InputDecoration(
                labelText: 'Unidad base (oz, g, ml, unidad)',
              ),
            ),
            TextField(
              controller: precioCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Precio por unidad base (\$)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final nombre = nombreCtrl.text.trim();
              final unidad = unidadCtrl.text.trim().isEmpty
                  ? 'unidad'
                  : unidadCtrl.text.trim();
              final precio =
                  double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0.0;
              if (nombre.isEmpty) return;

              final id =
                  insumoExistente?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString();
              final insumo = Insumo(
                id: id,
                nombre: nombre,
                unidad: unidad,
                precioUnitario: precio,
                actualizadoEn: DateTime.now(),
              );

              await context.read<InsumosController>().guardarInsumo(insumo);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
