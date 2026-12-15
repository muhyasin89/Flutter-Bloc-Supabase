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

  Future<void> _showFormDialog({ProductEntity? existing}) async {
    final formKey = GlobalKey<FormState>();
    final skuController = TextEditingController(text: existing?.sku ?? '');
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController = TextEditingController(
      text: existing?.description ?? '',
    );
    final categoryIdController = TextEditingController(
      text: existing?.categoryID ?? '',
    );
    final unitController = TextEditingController(
      text: existing?.unitOfMeasure ?? 'pcs',
    );
    final costController = TextEditingController(
      text: existing?.costPrice.toString() ?? '0',
    );
    final sellingController = TextEditingController(
      text: existing?.sellingPrice.toString() ?? '0',
    );
    var isActive = existing?.isActive ?? true;

    final bloc = context.read<ProductBloc>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'New Product' : 'Edit Product'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: skuController,
                        decoration: const InputDecoration(labelText: 'SKU'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Name'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: descController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      TextFormField(
                        controller: categoryIdController,
                        decoration: const InputDecoration(
                          labelText: 'Category ID',
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit of Measure',
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: costController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cost Price',
                        ),
                        validator: (v) => int.tryParse(v?.trim() ?? '') == null
                            ? 'Must be an integer'
                            : null,
                      ),
                      TextFormField(
                        controller: sellingController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Selling Price',
                        ),
                        validator: (v) => int.tryParse(v?.trim() ?? '') == null
                            ? 'Must be an integer'
                            : null,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Active'),
                        value: isActive,
                        onChanged: (value) =>
                            setDialogState(() => isActive = value),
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
                    final costPrice = int.parse(costController.text.trim());
                    final sellingPrice =
                        int.parse(sellingController.text.trim());

                    if (existing == null) {
                      bloc.add(
                        CreateProductRequested(
                          sku: skuController.text.trim(),
                          name: nameController.text.trim(),
                          description: descController.text.trim(),
                          categoryID: categoryIdController.text.trim(),
                          unitOfMeasure: unitController.text.trim(),
                          costPrice: costPrice,
                          sellingPrice: sellingPrice,
                          isActive: isActive,
                        ),
                      );
                    } else {
                      bloc.add(
                        UpdateProductRequested(
                          id: existing.id,
                          sku: skuController.text.trim(),
                          name: nameController.text.trim(),
                          description: descController.text.trim(),
                          categoryID: categoryIdController.text.trim(),
                          unitOfMeasure: unitController.text.trim(),
                          costPrice: costPrice,
                          sellingPrice: sellingPrice,
                          isActive: isActive,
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
      },
    );

    skuController.dispose();
    nameController.dispose();
    descController.dispose();
    categoryIdController.dispose();
    unitController.dispose();
    costController.dispose();
    sellingController.dispose();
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
