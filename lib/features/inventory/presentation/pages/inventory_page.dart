import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_bloc.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_event.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_state.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<InventoryBloc>().add(const LoadInventoryRequested());
  }

  Future<void> _showFormDialog({InventoryEntity? existing}) async {
    final formKey = GlobalKey<FormState>();
    final productIdController = TextEditingController(
      text: existing?.productId.toString() ?? '',
    );
    final warehouseIdController = TextEditingController(
      text: existing?.warehouseId.toString() ?? '',
    );
    final onHandController = TextEditingController(
      text: existing?.qualityOnHand ?? '',
    );
    final reserveController = TextEditingController(
      text: existing?.qualityReserve ?? '',
    );
    final reorderController = TextEditingController(
      text: existing?.reorderLevel ?? '',
    );

    final bloc = context.read<InventoryBloc>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(existing == null ? 'New Inventory' : 'Edit Inventory'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: productIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Product ID'),
                    validator: (v) => int.tryParse(v?.trim() ?? '') == null
                        ? 'Must be an integer'
                        : null,
                  ),
                  TextFormField(
                    controller: warehouseIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Warehouse ID',
                    ),
                    validator: (v) => int.tryParse(v?.trim() ?? '') == null
                        ? 'Must be an integer'
                        : null,
                  ),
                  TextFormField(
                    controller: onHandController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity On Hand',
                    ),
                  ),
                  TextFormField(
                    controller: reserveController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity Reserve',
                    ),
                  ),
                  TextFormField(
                    controller: reorderController,
                    decoration: const InputDecoration(
                      labelText: 'Reorder Level',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final productId = int.parse(productIdController.text.trim());
                final warehouseId =
                    int.parse(warehouseIdController.text.trim());
                final onHand = _nullIfEmpty(onHandController.text);
                final reserve = _nullIfEmpty(reserveController.text);
                final reorder = _nullIfEmpty(reorderController.text);

                if (existing == null) {
                  bloc.add(
                    CreateInventoryRequested(
                      productId: productId,
                      warehouseId: warehouseId,
                      qualityOnHand: onHand,
                      qualityReserve: reserve,
                      reorderLevel: reorder,
                    ),
                  );
                } else {
                  bloc.add(
                    UpdateInventoryRequested(
                      id: existing.id,
                      productId: productId,
                      warehouseId: warehouseId,
                      qualityOnHand: onHand,
                      qualityReserve: reserve,
                      reorderLevel: reorder,
                    ),
                  );
                }
                Navigator.of(dialogContext).pop();
              },
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        );
      },
    );

    productIdController.dispose();
    warehouseIdController.dispose();
    onHandController.dispose();
    reserveController.dispose();
    reorderController.dispose();
  }

  String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<InventoryBloc, InventoryState>(
        listener: (context, state) {
          if (state is InventoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is InventoryLoaded && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
          }
        },
        builder: (context, state) {
          if (state is InventoryLoading || state is InventoryInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is InventoryError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context
                        .read<InventoryBloc>()
                        .add(const LoadInventoryRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final items = (state as InventoryLoaded).items;
          if (items.isEmpty) {
            return const Center(child: Text('No inventory items yet'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<InventoryBloc>()
                  .add(const LoadInventoryRequested());
            },
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(
                    'Product #${item.productId} • Warehouse #${item.warehouseId}',
                  ),
                  subtitle: Text(
                    'On hand: ${item.qualityOnHand ?? '-'} | Reserve: ${item.qualityReserve ?? '-'} | Reorder: ${item.reorderLevel ?? '-'}',
                  ),
                  onTap: () => _showFormDialog(existing: item),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => context
                        .read<InventoryBloc>()
                        .add(DeleteInventoryRequested(id: item.id)),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
