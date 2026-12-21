/// A category shared by all users, such as a Total Job category or a part
/// shadow group.
class SharedCategory {
  final int id;
  final String name;

  const SharedCategory({required this.id, required this.name});

  factory SharedCategory.fromJson(Map<String, dynamic> json) => SharedCategory(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
  );
}

/// A part type assigned to a shared category.
class SharedCategoryPartType {
  final int id;
  final String name;

  const SharedCategoryPartType({required this.id, required this.name});

  factory SharedCategoryPartType.fromJson(Map<String, dynamic> json) =>
      SharedCategoryPartType(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
      );
}

/// A part shadow group with every part type in it.
class ShadowGroup {
  final int id;
  final String name;
  final List<SharedCategoryPartType> partTypes;

  const ShadowGroup({
    required this.id,
    required this.name,
    required this.partTypes,
  });

  factory ShadowGroup.fromJson(Map<String, dynamic> json) => ShadowGroup(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    partTypes: (json['part_types'] as List<dynamic>? ?? const [])
        .map((p) => SharedCategoryPartType.fromJson(p as Map<String, dynamic>))
        .toList(),
  );
}

/// A slang term that maps a common name to a part type.
class SlangTerm {
  final int id;
  final String term;

  const SlangTerm({required this.id, required this.term});

  factory SlangTerm.fromJson(Map<String, dynamic> json) =>
      SlangTerm(id: json['id'] as int, term: json['term'] as String? ?? '');
}

/// A part type with its slang terms.
class SlangPartType {
  final int id;
  final String name;
  final int lookups;
  final int applicationCount;
  final List<String> manufacturers;
  final List<SlangTerm> terms;

  const SlangPartType({
    required this.id,
    required this.name,
    required this.lookups,
    required this.applicationCount,
    required this.manufacturers,
    required this.terms,
  });

  factory SlangPartType.fromJson(Map<String, dynamic> json) => SlangPartType(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    lookups: json['lookups'] as int? ?? 0,
    applicationCount: json['application_count'] as int? ?? 0,
    manufacturers: (json['manufacturers'] as List<dynamic>? ?? const [])
        .cast<String>(),
    terms: (json['terms'] as List<dynamic>? ?? const [])
        .map((t) => SlangTerm.fromJson(t as Map<String, dynamic>))
        .toList(),
  );
}
