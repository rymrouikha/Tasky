import 'package:tasky/data/models/enums.dart';

/// Criteria of the Browse tasks filter sheet (screen H3).
///
/// All fields are optional; an unset field means "do not filter on this".
/// To reset everything use [TaskFilter.empty].
class TaskFilter {
  const TaskFilter({
    this.query = '',
    this.categories = const {},
    this.minBudget,
    this.maxBudget,
    this.city,
    this.mode,
    this.deadline = DeadlineFilter.any,
  });

  static const TaskFilter empty = TaskFilter();

  /// Free text matched against title and description.
  final String query;

  /// Empty set = all categories.
  final Set<TaskCategory> categories;
  final int? minBudget;
  final int? maxBudget;

  /// Applies to in-person tasks only. Remote tasks can be done from anywhere,
  /// so they always pass the city filter.
  final String? city;

  /// Null = both remote and in-person.
  final WorkMode? mode;
  final DeadlineFilter deadline;

  /// Number shown on the "Filters" button. The search text is not counted:
  /// it has its own field.
  int get activeCount {
    var count = 0;
    if (categories.isNotEmpty) count++;
    if (minBudget != null || maxBudget != null) count++;
    if (city != null) count++;
    if (mode != null) count++;
    if (deadline != DeadlineFilter.any) count++;
    return count;
  }

  /// Copy with some fields replaced. To CLEAR a single field, build a new
  /// [TaskFilter] instead (a nullable field cannot be reset to null here).
  TaskFilter copyWith({
    String? query,
    Set<TaskCategory>? categories,
    int? minBudget,
    int? maxBudget,
    String? city,
    WorkMode? mode,
    DeadlineFilter? deadline,
  }) {
    return TaskFilter(
      query: query ?? this.query,
      categories: categories ?? this.categories,
      minBudget: minBudget ?? this.minBudget,
      maxBudget: maxBudget ?? this.maxBudget,
      city: city ?? this.city,
      mode: mode ?? this.mode,
      deadline: deadline ?? this.deadline,
    );
  }
}

/// Criteria of the Find a provider screen (H4).
class ProviderFilter {
  const ProviderFilter({
    this.query = '',
    this.category,
    this.city,
    this.badge,
    this.minRating,
  });

  static const ProviderFilter empty = ProviderFilter();

  /// Matched against the provider's name and custom skill tags.
  final String query;
  final TaskCategory? category;
  final String? city;

  /// Only providers with this badge VERIFIED.
  final BadgeType? badge;

  /// For the "4+" chip, use 4.0. Compared with the provider-role average.
  final double? minRating;
}
