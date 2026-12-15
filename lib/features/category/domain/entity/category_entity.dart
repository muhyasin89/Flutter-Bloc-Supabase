import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final int? parentID;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.description,
    this.parentID,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        parentID,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}
