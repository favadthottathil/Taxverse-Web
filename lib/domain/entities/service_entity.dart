class ServiceEntity {
  final String title;
  final String description;
  
  /// Path of the bundled SVG icon.
  final String iconAsset;

  const ServiceEntity({
    required this.title,
    required this.description,
    required this.iconAsset,
  });
}
