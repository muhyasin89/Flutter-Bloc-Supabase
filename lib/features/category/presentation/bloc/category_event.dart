import 'package:equatable/equatable.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoriesRequested extends CategoryEvent {
  const LoadCategoriesRequested();
}

class CreateCategoryRequested extends CategoryEvent {
  final String name;
  final String description;
  final int? parentID;

  const CreateCategoryRequested({
    required this.name,
    required this.description,
    this.parentID,
  });

  @override
  List<Object?> get props => [name, description, parentID];
}

class UpdateCategoryRequested extends CategoryEvent {
  final String id;
  final String name;
  final String description;
  final int? parentID;

  const UpdateCategoryRequested({
    required this.id,
    required this.name,
    required this.description,
    this.parentID,
  });

  @override
  List<Object?> get props => [id, name, description, parentID];
}

class DeleteCategoryRequested extends CategoryEvent {
  final String id;

  const DeleteCategoryRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
