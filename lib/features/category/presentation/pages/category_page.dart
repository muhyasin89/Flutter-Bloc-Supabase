import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/category/domain/entity/category_entity.dart';
import 'package:pacak/features/category/presentation/bloc/category_bloc.dart';
import 'package:pacak/features/category/presentation/bloc/category_event.dart';
import 'package:pacak/features/category/presentation/bloc/category_state.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const LoadCategoriesRequested());
  }

  Future<void> _showFormDialog({CategoryEntity? existing}) {
    final bloc = context.read<CategoryBloc>();
    return showDialog<void>(
      context: context,
      builder: (_) => _CategoryFormDialog(
        existing: existing,
        onSubmit: (name, description, parentID) {
          if (existing == null) {
            bloc.add(
              CreateCategoryRequested(
                name: name,
                description: description,
                parentID: parentID,
              ),
            );
          } else {
            bloc.add(
              UpdateCategoryRequested(
                id: existing.id,
                name: name,
                description: description,
                parentID: parentID,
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
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<CategoryBloc, CategoryState>(
        listener: (context, state) {
          if (state is CategoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is CategoryLoaded && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
          }
        },
        builder: (context, state) {
          if (state is CategoryLoading || state is CategoryInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CategoryError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context
                        .read<CategoryBloc>()
                        .add(const LoadCategoriesRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final categories = (state as CategoryLoaded).categories;
          if (categories.isEmpty) {
            return const Center(child: Text('No categories yet'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<CategoryBloc>()
                  .add(const LoadCategoriesRequested());
            },
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  title: Text(category.name),
                  subtitle: Text(
                    category.description.isEmpty
                        ? 'No description'
                        : category.description,
                  ),
                  onTap: () => _showFormDialog(existing: category),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => context
                        .read<CategoryBloc>()
                        .add(DeleteCategoryRequested(id: category.id)),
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

class _CategoryFormDialog extends StatefulWidget {
  final CategoryEntity? existing;
  final void Function(String name, String description, int? parentID) onSubmit;

  const _CategoryFormDialog({
    required this.existing,
    required this.onSubmit,
  });

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _parentIdController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _parentIdController = TextEditingController(
      text: widget.existing?.parentID?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _parentIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      title: Text(isNew ? 'New Category' : 'Edit Category'),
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
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextFormField(
                controller: _parentIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Parent ID (optional)',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  return int.tryParse(v.trim()) == null
                      ? 'Must be an integer'
                      : null;
                },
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
            final parentText = _parentIdController.text.trim();
            final parentID = parentText.isEmpty ? null : int.parse(parentText);
            widget.onSubmit(
              _nameController.text.trim(),
              _descController.text.trim(),
              parentID,
            );
            Navigator.of(context).pop();
          },
          child: Text(isNew ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
