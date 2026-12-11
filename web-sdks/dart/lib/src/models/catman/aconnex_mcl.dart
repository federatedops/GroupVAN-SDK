/// One manufacturer line in an AConneX MCL catalog.
class MclLine {
  final String code;
  final String description;

  const MclLine({required this.code, required this.description});

  factory MclLine.fromJson(Map<String, dynamic> json) => MclLine(
    code: json['code'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );
}

/// A line whose description differs between the live and uploaded catalog.
class MclLineChange {
  final String code;
  final String before;
  final String after;

  const MclLineChange({
    required this.code,
    required this.before,
    required this.after,
  });

  factory MclLineChange.fromJson(Map<String, dynamic> json) => MclLineChange(
    code: json['code'] as String? ?? '',
    before: json['before'] as String? ?? '',
    after: json['after'] as String? ?? '',
  );
}

/// What an upload would do (or did) to one AConneX MCL catalog.
class MclCatalogSummary {
  final String name;

  /// The name the file had in the upload, e.g. `BERRODIN1` for `BERRODIN`.
  final String uploadedAs;

  /// `changed`, `unchanged` or `invalid`.
  final String status;
  final String? error;
  final int linesBefore;
  final int? linesAfter;
  final List<MclLine> added;
  final List<MclLine> removed;
  final List<MclLineChange> changed;

  const MclCatalogSummary({
    required this.name,
    required this.uploadedAs,
    required this.status,
    required this.error,
    required this.linesBefore,
    required this.linesAfter,
    required this.added,
    required this.removed,
    required this.changed,
  });

  factory MclCatalogSummary.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        (json[key] as List<dynamic>? ?? [])
            .map((item) => parse(item as Map<String, dynamic>))
            .toList();
    return MclCatalogSummary(
      name: json['name'] as String,
      uploadedAs: json['uploaded_as'] as String? ?? json['name'] as String,
      status: json['status'] as String,
      error: json['error'] as String?,
      linesBefore: json['lines_before'] as int? ?? 0,
      linesAfter: json['lines_after'] as int?,
      added: list('added', MclLine.fromJson),
      removed: list('removed', MclLine.fromJson),
      changed: list('changed', MclLineChange.fromJson),
    );
  }
}

/// An uploaded file that matches no existing catalog.
class MclIgnoredFile {
  final String name;

  /// The closest existing catalog name, when one is close enough to suggest.
  final String? didYouMean;

  const MclIgnoredFile({required this.name, required this.didYouMean});

  factory MclIgnoredFile.fromJson(Map<String, dynamic> json) => MclIgnoredFile(
    name: json['name'] as String,
    didYouMean: json['did_you_mean'] as String?,
  );
}

/// Result of previewing or publishing an AConneX MCL upload.
class MclUploadSummary {
  final List<MclCatalogSummary> catalogs;

  /// Files in the upload that match no existing catalog.
  final List<MclIgnoredFile> ignored;

  const MclUploadSummary({required this.catalogs, required this.ignored});

  factory MclUploadSummary.fromJson(Map<String, dynamic> json) =>
      MclUploadSummary(
        catalogs: (json['catalogs'] as List<dynamic>? ?? [])
            .map((c) => MclCatalogSummary.fromJson(c as Map<String, dynamic>))
            .toList(),
        ignored: (json['ignored'] as List<dynamic>? ?? [])
            .map((i) => MclIgnoredFile.fromJson(i as Map<String, dynamic>))
            .toList(),
      );
}
