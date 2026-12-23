import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/warehouse/domain/entity/warehouse_entity.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_bloc.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_event.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_state.dart';

class WarehousePage extends StatefulWidget {
  const WarehousePage({super.key});

  @override
  State<WarehousePage> createState() => _WarehousePageState();
}

class _WarehousePageState extends State<WarehousePage> {
  @override
  void initState() {
    super.initState();
    context.read<WarehouseBloc>().add(const LoadWarehousesRequested());
  }

  Future<void> _showFormDialog({WarehouseEntity? existing}) {
    final bloc = context.read<WarehouseBloc>();
    return showDialog<void>(
      context: context,
      builder: (_) => _WarehouseFormDialog(
        existing: existing,
        onSubmit: ({
          required String name,
          WarehouseLocation? location,
          required bool isActive,
        }) {
          if (existing == null) {
            bloc.add(
              CreateWarehouseRequested(
                name: name,
                location: location,
                isActive: isActive,
              ),
            );
          } else {
            bloc.add(
              UpdateWarehouseRequested(
                id: existing.id,
                name: name,
                location: location,
                isActive: isActive,
              ),
            );
          }
        },
      ),
    );
  }

  String _formatLocation(WarehouseLocation? location) {
    if (location == null) return 'No location';
    return 'Long: ${location.long}, Lat: ${location.lat}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Warehouses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<WarehouseBloc, WarehouseState>(
        listener: (context, state) {
          if (state is WarehouseError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is WarehouseLoaded && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
          }
        },
        builder: (context, state) {
          if (state is WarehouseLoading || state is WarehouseInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WarehouseError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context
                        .read<WarehouseBloc>()
                        .add(const LoadWarehousesRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final warehouses = (state as WarehouseLoaded).warehouses;
          if (warehouses.isEmpty) {
            return const Center(child: Text('No warehouses yet'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<WarehouseBloc>()
                  .add(const LoadWarehousesRequested());
            },
            child: ListView.builder(
              itemCount: warehouses.length,
              itemBuilder: (context, index) {
                final warehouse = warehouses[index];
                return ListTile(
                  title: Text(warehouse.name ?? 'Unnamed Warehouse'),
                  subtitle: Text(
                    '${_formatLocation(warehouse.location)} • ${warehouse.isActive ? 'Active' : 'Inactive'}',
                  ),
                  onTap: () => _showFormDialog(existing: warehouse),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => context
                        .read<WarehouseBloc>()
                        .add(DeleteWarehouseRequested(id: warehouse.id)),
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

class _WarehouseFormDialog extends StatefulWidget {
  final WarehouseEntity? existing;
  final void Function({
    required String name,
    WarehouseLocation? location,
    required bool isActive,
  }) onSubmit;

  const _WarehouseFormDialog({
    required this.existing,
    required this.onSubmit,
  });

  @override
  State<_WarehouseFormDialog> createState() => _WarehouseFormDialogState();
}

class _WarehouseFormDialogState extends State<_WarehouseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _longController;
  late final TextEditingController _latController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _longController = TextEditingController(
      text: existing?.location?.long.toString() ?? '',
    );
    _latController = TextEditingController(
      text: existing?.location?.lat.toString() ?? '',
    );
    _isActive = existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _longController.dispose();
    _latController.dispose();
    super.dispose();
  }

  String? _validateCoordinate(String? value, String otherText) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return otherText.trim().isNotEmpty ? 'Required with pair' : null;
    }
    return double.tryParse(text) == null ? 'Must be a number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? 'New Warehouse' : 'Edit Warehouse'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _longController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Longitude (e.g. 6.2219612)',
                ),
                validator: (v) => _validateCoordinate(v, _latController.text),
              ),
              TextFormField(
                controller: _latController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Latitude (e.g. 106.7326391)',
                ),
                validator: (v) => _validateCoordinate(v, _longController.text),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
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
            final longText = _longController.text.trim();
            final latText = _latController.text.trim();
            final location = (longText.isNotEmpty && latText.isNotEmpty)
                ? WarehouseLocation(
                    long: double.parse(longText),
                    lat: double.parse(latText),
                  )
                : null;

            widget.onSubmit(
              name: _nameController.text.trim(),
              location: location,
              isActive: _isActive,
            );
            Navigator.of(context).pop();
          },
          child: Text(isNew ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
