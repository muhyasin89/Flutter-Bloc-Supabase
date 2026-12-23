import 'package:equatable/equatable.dart';

class WarehouseLocation extends Equatable {
  final double long;
  final double lat;

  const WarehouseLocation({
    required this.long,
    required this.lat,
  });

  Map<String, dynamic> toJson() => {
        'long': long,
        'lat': lat,
      };

  @override
  List<Object?> get props => [long, lat];
}

class WarehouseEntity extends Equatable {
  final String id;
  final String? userId;
  final String? name;
  final WarehouseLocation? location;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const WarehouseEntity({
    required this.id,
    this.userId,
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
        userId,
        name,
        location,
        isActive,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}
