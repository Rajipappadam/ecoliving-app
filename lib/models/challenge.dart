/// challenge.dart
///
/// Main data model for eco-friendly challenges in the app.
/// Used for Firestore CRUD, UI display, and serialization/deserialization.
class Challenge {
  /// Firestore document ID for the challenge
  final String id;

  /// Challenge title (e.g., "Plant a Tree")
  final String title;

  /// Unique code for the challenge
  final String code;

  /// Date of the challenge (YYYY-MM-DD)
  final String date;

  /// Time of the challenge (HH:mm)
  final String time;

  /// Points awarded for completing the challenge
  final int points;

  /// Amount of carbon saved (numeric, e.g., 2.0 for 2kg)
  final double carbonSaved;

  /// Amount of waste saved (numeric, e.g., 1.0 for 1kg)
  final double wasteSaved;

  /// Amount of water saved (numeric, e.g., 5.0 for 5L)
  final double waterSaved;

  /// Creates a Challenge instance. Used throughout the app for CRUD and UI.
  Challenge({
    required this.id,
    required this.title,
    required this.code,
    required this.date,
    required this.time,
    required this.points,
    required this.carbonSaved,
    required this.wasteSaved,
    required this.waterSaved,
  });

  /// Creates a Challenge from a Firestore document map.
  factory Challenge.fromMap(Map<String, dynamic> data, String documentId) {
    return Challenge(
      id: documentId,
      title: data['title'] ?? '',
      code: data['code'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      points: data['points'] ?? 0,
      carbonSaved:
          (data['carbonSaved'] is int)
              ? (data['carbonSaved'] as int).toDouble()
              : (data['carbonSaved'] is double)
              ? data['carbonSaved']
              : double.tryParse(data['carbonSaved']?.toString() ?? '0') ?? 0,
      wasteSaved:
          (data['wasteSaved'] is int)
              ? (data['wasteSaved'] as int).toDouble()
              : (data['wasteSaved'] is double)
              ? data['wasteSaved']
              : double.tryParse(data['wasteSaved']?.toString() ?? '0') ?? 0,
      waterSaved:
          (data['waterSaved'] is int)
              ? (data['waterSaved'] as int).toDouble()
              : (data['waterSaved'] is double)
              ? data['waterSaved']
              : double.tryParse(data['waterSaved']?.toString() ?? '0') ?? 0,
    );
  }

  /// Converts a Challenge to a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'code': code,
      'date': date,
      'time': time,
      'points': points,
      'carbonSaved': carbonSaved,
      'wasteSaved': wasteSaved,
      'waterSaved': waterSaved,
    };
  }
}
