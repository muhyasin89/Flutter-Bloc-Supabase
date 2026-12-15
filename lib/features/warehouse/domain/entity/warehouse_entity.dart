import 'package:equatable/equatable.dart';

class WarehouseEntity extends Equatable {
  final String id;
  final String? name;
  final String? location;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const WarehouseEntity({
    required this.id,
    this.name,
    this.location,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        location,
        isActive,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}
