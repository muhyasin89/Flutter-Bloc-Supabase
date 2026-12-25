import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_bloc.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_event.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_state.dart';
import 'package:pacak/features/sync/domain/entities/sync_models.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_event.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_state.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  int? _shownConflictOutboxId;

  @override
  void initState() {
    super.initState();
    context.read<InventoryBloc>().add(const LoadInventoryRequested());
    context.read<SyncBloc>().add(const SyncStarted());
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

  Future<void> _showConflictDialog(SyncConflictInfo conflict) async {
    final syncBloc = context.read<SyncBloc>();
    final choice = await showDialog<ConflictResolutionChoice>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ThreeWayConflictDialog(conflict: conflict),
    );

    if (choice != null && mounted) {
      _shownConflictOutboxId = null;
      syncBloc.add(
        SyncConflictResolved(outboxId: conflict.outboxId, choice: choice),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          BlocBuilder<SyncBloc, SyncState>(
            builder: (context, syncState) {
              return IconButton(
                tooltip: 'Sync now',
                onPressed: syncState is SyncInProgress
                    ? null
                    : () =>
                        context.read<SyncBloc>().add(const SyncRequested()),
                icon: syncState is SyncInProgress
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          BlocConsumer<SyncBloc, SyncState>(
            listener: (context, syncState) {
              if (syncState is SyncConflictDetected &&
                  _shownConflictOutboxId != syncState.conflict.outboxId) {
                _shownConflictOutboxId = syncState.conflict.outboxId;
                _showConflictDialog(syncState.conflict);
              } else if (syncState is SyncRollbackOccurred) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Reverted ${syncState.rollback.operation}: ${syncState.rollback.message}',
                    ),
                    backgroundColor: Colors.orange.shade800,
                  ),
                );
              }
            },
            builder: (context, syncState) {
              return _SyncStatusBanner(
                state: syncState,
                onResolveConflict: syncState is SyncConflictDetected
                    ? () => _showConflictDialog(syncState.conflict)
                    : null,
              );
            },
          ),
          Expanded(
            child: BlocConsumer<InventoryBloc, InventoryState>(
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
                    context.read<SyncBloc>().add(const SyncRequested());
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
                          'On hand: ${item.qualityOnHand ?? '-'} | Reserve: ${item.qualityReserve ?? '-'} | Reorder: ${item.reorderLevel ?? '-'} • v${item.serverVersion}',
                        ),
                        onTap: () => _showFormDialog(existing: item),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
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
          ),
        ],
      ),
    );
  }
}

class _SyncStatusBanner extends StatelessWidget {
  final SyncState state;
  final VoidCallback? onResolveConflict;

  const _SyncStatusBanner({
    required this.state,
    this.onResolveConflict,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final String text;
    if (state is SyncConflictDetected) {
      bgColor = Colors.amber.shade100;
      text = 'Sync paused: version conflict detected';
    } else if (!state.isOnline) {
      bgColor = Colors.grey.shade300;
      text = 'Offline • ${state.pendingCount} pending change(s)';
    } else if (state is SyncInProgress) {
      bgColor = Colors.blue.shade50;
      text = 'Syncing ${state.pendingCount} pending change(s)...';
    } else if (state is SyncFailure) {
      bgColor = Colors.red.shade50;
      text = 'Sync paused (${state.pendingCount} pending): ${(state as SyncFailure).message}';
    } else if (state.pendingCount > 0) {
      bgColor = Colors.orange.shade50;
      text = '${state.pendingCount} change(s) queued';
    } else {
      bgColor = Colors.green.shade50;
      text = 'All changes synced';
    }

    return Material(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
            if (onResolveConflict != null)
              TextButton(
                onPressed: onResolveConflict,
                child: const Text('Resolve'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThreeWayConflictDialog extends StatelessWidget {
  final SyncConflictInfo conflict;

  const _ThreeWayConflictDialog({required this.conflict});

  String _summarize(InventoryEntity item) {
    return 'v${item.serverVersion} • On hand: ${item.qualityOnHand ?? '-'} | '
        'Reserve: ${item.qualityReserve ?? '-'} | Reorder: ${item.reorderLevel ?? '-'}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sync Conflict Detected (409)'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Operation: ${conflict.operation} on item ${conflict.entityId}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (conflict.baseItem != null) ...[
              const Text('Before Edit (Base):',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(_summarize(conflict.baseItem!)),
              const SizedBox(height: 8),
            ],
            const Text('Your Offline Edit (Local):',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(_summarize(conflict.localItem)),
            const SizedBox(height: 8),
            const Text('Current Server Version:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(_summarize(conflict.serverItem)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(ConflictResolutionChoice.acceptServer),
          child: const Text('Accept Server'),
        ),
        ElevatedButton(
          onPressed: () =>
              Navigator.of(context).pop(ConflictResolutionChoice.keepLocal),
          child: const Text('Keep Local'),
        ),
      ],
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
