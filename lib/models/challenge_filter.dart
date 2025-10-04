/// challenge_filter.dart
///
/// Model for filtering and sorting challenge queries in Firestore.
/// Used by the UI to build advanced queries (multiple fields, ranges, sort order).
class ChallengeFilter {
  final String? title;
  final String? code;
  final int? minPoints;
  final int? maxPoints;
  final double? minCarbonSaved;
  final double? maxCarbonSaved;
  final double? minWasteSaved;
  final double? maxWasteSaved;
  final double? minWaterSaved;
  final double? maxWaterSaved;

  /// Field to sort by (e.g., 'title', 'points', 'date', etc.)
  final String? sortBy;

  /// Whether to sort descending (default: false)
  final bool sortDescending;

  /// Creates a filter for challenge queries. All fields are optional.
  /// Used in Firestore query builders for advanced filtering and sorting.
  const ChallengeFilter({
    this.title,
    this.code,
    this.minPoints,
    this.maxPoints,
    this.minCarbonSaved,
    this.maxCarbonSaved,
    this.minWasteSaved,
    this.maxWasteSaved,
    this.minWaterSaved,
    this.maxWaterSaved,
    this.sortBy,
    this.sortDescending = false,
  });
}
