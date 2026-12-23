import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/warehouse/domain/entity/warehouse_entity.dart';
import 'package:pacak/features/warehouse/domain/repository/warehouse_repository.dart';

class GetWarehousesUsecase implements Usecase<List<WarehouseEntity>, NoParams> {
  final WarehouseRepository repository;

  GetWarehousesUsecase({required this.repository});

  @override
  Future<Either<Failure, List<WarehouseEntity>>> call(NoParams params) {
    return repository.getWarehouses();
  }
}

class GetWarehouseByIdUsecase implements Usecase<WarehouseEntity, String> {
  final WarehouseRepository repository;

  GetWarehouseByIdUsecase({required this.repository});

  @override
  Future<Either<Failure, WarehouseEntity>> call(String id) {
    return repository.getWarehouseById(id);
  }
}

class CreateWarehouseUsecase
    implements Usecase<WarehouseEntity, CreateWarehouseParams> {
  final WarehouseRepository repository;

  CreateWarehouseUsecase({required this.repository});

  @override
  Future<Either<Failure, WarehouseEntity>> call(CreateWarehouseParams params) {
    return repository.createWarehouse(
      name: params.name,
      location: params.location,
      isActive: params.isActive,
    );
  }
}

class CreateWarehouseParams extends Equatable {
  final String name;
  final WarehouseLocation? location;
  final bool isActive;

  const CreateWarehouseParams({
    required this.name,
    this.location,
    required this.isActive,
  });

  @override
  List<Object?> get props => [name, location, isActive];
}

class UpdateWarehouseUsecase
    implements Usecase<WarehouseEntity, UpdateWarehouseParams> {
  final WarehouseRepository repository;

  UpdateWarehouseUsecase({required this.repository});

  @override
  Future<Either<Failure, WarehouseEntity>> call(UpdateWarehouseParams params) {
    return repository.updateWarehouse(
      id: params.id,
      name: params.name,
      location: params.location,
      isActive: params.isActive,
    );
  }
}

class UpdateWarehouseParams extends Equatable {
  final String id;
  final String name;
  final WarehouseLocation? location;
  final bool isActive;

  const UpdateWarehouseParams({
    required this.id,
    required this.name,
    this.location,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name, location, isActive];
}

class DeleteWarehouseUsecase implements Usecase<void, String> {
  final WarehouseRepository repository;

  DeleteWarehouseUsecase({required this.repository});

  @override
  Future<Either<Failure, void>> call(String id) {
    return repository.deleteWarehouse(id);
  }
}
