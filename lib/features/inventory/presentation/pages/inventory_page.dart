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

  Future<void> _showFormDialog({InventoryEntity? existing}) {
    final bloc = context.read<InventoryBloc>();
    return showDialog<void>(
      context: context,
      builder: (_) => _InventoryFormDialog(
        existing: existing,
        onSubmit: ({
          required int productId,
          required int warehouseId,
          String? qualityOnHand,
          String? qualityReserve,
          String? reorderLevel,
        }) {
          if (existing == null) {
            bloc.add(
              CreateInventoryRequested(
                productId: productId,
                warehouseId: warehouseId,
                qualityOnHand: qualityOnHand,
                qualityReserve: qualityReserve,
                reorderLevel: reorderLevel,
              ),
            );
          } else {
            bloc.add(
              UpdateInventoryRequested(
                id: existing.id,
                productId: productId,
                warehouseId: warehouseId,
                qualityOnHand: qualityOnHand,
                qualityReserve: qualityReserve,
                reorderLevel: reorderLevel,
              ),
            );
          }
        },
      ),
    );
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

class _InventoryFormDialog extends StatefulWidget {
  final InventoryEntity? existing;
  final void Function({
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  }) onSubmit;

  const _InventoryFormDialog({
    required this.existing,
    required this.onSubmit,
  });

  @override
  State<_InventoryFormDialog> createState() => _InventoryFormDialogState();
}

class _InventoryFormDialogState extends State<_InventoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _productIdController;
  late final TextEditingController _warehouseIdController;
  late final TextEditingController _onHandController;
  late final TextEditingController _reserveController;
  late final TextEditingController _reorderController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _productIdController = TextEditingController(
      text: existing?.productId.toString() ?? '',
    );
    _warehouseIdController = TextEditingController(
      text: existing?.warehouseId.toString() ?? '',
    );
    _onHandController = TextEditingController(
      text: existing?.qualityOnHand ?? '',
    );
    _reserveController = TextEditingController(
      text: existing?.qualityReserve ?? '',
    );
    _reorderController = TextEditingController(
      text: existing?.reorderLevel ?? '',
    );
  }

  @override
  void dispose() {
    _productIdController.dispose();
    _warehouseIdController.dispose();
    _onHandController.dispose();
    _reserveController.dispose();
    _reorderController.dispose();
    super.dispose();
  }

  String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? 'New Inventory' : 'Edit Inventory'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _productIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Product ID'),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null
                    ? 'Must be an integer'
                    : null,
              ),
              TextFormField(
                controller: _warehouseIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Warehouse ID'),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null
                    ? 'Must be an integer'
                    : null,
              ),
              TextFormField(
                controller: _onHandController,
                decoration: const InputDecoration(
                  labelText: 'Quantity On Hand',
                ),
              ),
              TextFormField(
                controller: _reserveController,
                decoration: const InputDecoration(
                  labelText: 'Quantity Reserve',
                ),
              ),
              TextFormField(
                controller: _reorderController,
                decoration: const InputDecoration(labelText: 'Reorder Level'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            widget.onSubmit(
              productId: int.parse(_productIdController.text.trim()),
              warehouseId: int.parse(_warehouseIdController.text.trim()),
              qualityOnHand: _nullIfEmpty(_onHandController.text),
              qualityReserve: _nullIfEmpty(_reserveController.text),
              reorderLevel: _nullIfEmpty(_reorderController.text),
            );
            Navigator.of(context).pop();
          },
          child: Text(isNew ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
