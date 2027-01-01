import '../../domain/entities/service_entity.dart';

class ServiceModel extends ServiceEntity {
  const ServiceModel({
    required super.title,
    required super.description,
    required super.iconAsset,
  });
}
