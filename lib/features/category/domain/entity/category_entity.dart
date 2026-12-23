import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String? userId;
  final String name;
  final String description;
  final int? parentID;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const CategoryEntity({
    required this.id,
    this.userId,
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
        userId,
        name,
        description,
        parentID,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}
