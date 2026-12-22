import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/product/domain/entity/product_entity.dart';
import 'package:pacak/features/product/presentation/bloc/product_bloc.dart';
import 'package:pacak/features/product/presentation/bloc/product_event.dart';
import 'package:pacak/features/product/presentation/bloc/product_state.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const LoadProductsRequested());
  }

  Future<void> _showFormDialog({ProductEntity? existing}) {
    final bloc = context.read<ProductBloc>();
    return showDialog<void>(
      context: context,
      builder: (_) => _ProductFormDialog(
        existing: existing,
        onSubmit: ({
          required String sku,
          required String name,
          required String description,
          required String categoryID,
          required String unitOfMeasure,
          required int costPrice,
          required int sellingPrice,
          required bool isActive,
        }) {
          if (existing == null) {
            bloc.add(
              CreateProductRequested(
                sku: sku,
                name: name,
                description: description,
                categoryID: categoryID,
                unitOfMeasure: unitOfMeasure,
                costPrice: costPrice,
                sellingPrice: sellingPrice,
                isActive: isActive,
              ),
            );
          } else {
            bloc.add(
              UpdateProductRequested(
                id: existing.id,
                sku: sku,
                name: name,
                description: description,
                categoryID: categoryID,
                unitOfMeasure: unitOfMeasure,
                costPrice: costPrice,
                sellingPrice: sellingPrice,
                isActive: isActive,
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
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is ProductLoaded && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
          }
        },
        builder: (context, state) {
          if (state is ProductLoading || state is ProductInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context
                        .read<ProductBloc>()
                        .add(const LoadProductsRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final products = (state as ProductLoaded).products;
          if (products.isEmpty) {
            return const Center(child: Text('No products yet'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProductBloc>().add(const LoadProductsRequested());
            },
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ListTile(
                  title: Text('${product.name} (${product.sku})'),
                  subtitle: Text(
                    'Sell: ${product.sellingPrice} • ${product.unitOfMeasure}',
                  ),
                  onTap: () => _showFormDialog(existing: product),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => context
                        .read<ProductBloc>()
                        .add(DeleteProductRequested(id: product.id)),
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

class _ProductFormDialog extends StatefulWidget {
  final ProductEntity? existing;
  final void Function({
    required String sku,
    required String name,
    required String description,
    required String categoryID,
    required String unitOfMeasure,
    required int costPrice,
    required int sellingPrice,
    required bool isActive,
  }) onSubmit;

  const _ProductFormDialog({
    required this.existing,
    required this.onSubmit,
  });

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _skuController;
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _categoryIdController;
  late final TextEditingController _unitController;
  late final TextEditingController _costController;
  late final TextEditingController _sellingController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _skuController = TextEditingController(text: existing?.sku ?? '');
    _nameController = TextEditingController(text: existing?.name ?? '');
    _descController = TextEditingController(text: existing?.description ?? '');
    _categoryIdController = TextEditingController(
      text: existing?.categoryID ?? '',
    );
    _unitController = TextEditingController(
      text: existing?.unitOfMeasure ?? 'pcs',
    );
    _costController = TextEditingController(
      text: existing?.costPrice.toString() ?? '0',
    );
    _sellingController = TextEditingController(
      text: existing?.sellingPrice.toString() ?? '0',
    );
    _isActive = existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _descController.dispose();
    _categoryIdController.dispose();
    _unitController.dispose();
    _costController.dispose();
    _sellingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? 'New Product' : 'Edit Product'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _skuController,
                decoration: const InputDecoration(labelText: 'SKU'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextFormField(
                controller: _categoryIdController,
                decoration: const InputDecoration(labelText: 'Category ID'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(labelText: 'Unit of Measure'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _costController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cost Price'),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null
                    ? 'Must be an integer'
                    : null,
              ),
              TextFormField(
                controller: _sellingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Selling Price'),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null
                    ? 'Must be an integer'
                    : null,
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
            widget.onSubmit(
              sku: _skuController.text.trim(),
              name: _nameController.text.trim(),
              description: _descController.text.trim(),
              categoryID: _categoryIdController.text.trim(),
              unitOfMeasure: _unitController.text.trim(),
              costPrice: int.parse(_costController.text.trim()),
              sellingPrice: int.parse(_sellingController.text.trim()),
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
