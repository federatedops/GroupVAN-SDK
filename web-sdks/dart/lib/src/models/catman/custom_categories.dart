/// A custom category belonging to the authenticated user.
class CustomCategory {
  final int id;
  final String name;

  const CustomCategory({required this.id, required this.name});

  factory CustomCategory.fromJson(Map<String, dynamic> json) => CustomCategory(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
  );
}

/// A part type assigned to a custom category.
class CustomCategoryPartType {
  final int id;
  final String name;

  const CustomCategoryPartType({required this.id, required this.name});

  factory CustomCategoryPartType.fromJson(Map<String, dynamic> json) =>
      CustomCategoryPartType(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
      );
}
