import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Education entry synchronized with the Django REST Framework API
/// (`/api/v1/education/`).
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institution,
    required this.degree,
    required this.period,
    this.courses = const [],
    this.thumbnail = '',
    this.order = 0,
    this.id,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  /// Primary key assigned by Django; never sent when creating an entry.
  @JsonKey(includeToJson: false)
  final int? id;
  final String institution;

  /// Degree or study program, e.g. `Bachelor of Computer Science`.
  final String degree;

  /// Human readable period, e.g. `2025 - Now`.
  final String period;
  @JsonKey(defaultValue: <String>[])
  final List<String> courses;

  /// Optional logo URL; Django stores an empty string when it is not set.
  @JsonKey(defaultValue: '')
  final String thumbnail;

  /// Display order used by the Django `Meta.ordering`.
  @JsonKey(defaultValue: 0)
  final int order;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
