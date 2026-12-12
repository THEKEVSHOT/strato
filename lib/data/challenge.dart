import 'dart:ui';

/// A string translated per language code, e.g. `{"en": "...", "es": "..."}`.
/// Challenge content is data, not UI copy, so it is localized here rather
/// than in the ARB files.
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    final values = Map<String, String>.from(json);
    for (final language in ['en', 'es']) {
      if (values[language]?.trim().isNotEmpty != true) {
        throw FormatException('Missing challenge translation: $language');
      }
    }
    return LocalizedText(values);
  }

  String resolve(Locale locale) =>
      values[locale.languageCode] ?? values['en'] ?? values.values.first;
}

enum DurationUnit { minutes, hours, days }

/// A suggested time commitment. The unit is flexible so a challenge can take
/// minutes, hours or days.
class ChallengeDuration {
  const ChallengeDuration({required this.value, required this.unit});

  final int value;
  final DurationUnit unit;

  factory ChallengeDuration.fromJson(Map<String, dynamic> json) {
    final value = json['value'];
    final unit = DurationUnit.values.asNameMap()[json['unit']];
    if (value is! int || value <= 0 || unit == null) {
      throw const FormatException('Invalid challenge duration');
    }
    return ChallengeDuration(value: value, unit: unit);
  }
}

class Challenge {
  const Challenge({
    required this.id,
    required this.number,
    required this.title,
    required this.description,
    required this.duration,
    required this.tips,
  });

  final String id;

  /// Stable, human-facing number ("Challenge #3"). Explicit in the catalogue
  /// so reordering the list never renumbers challenges.
  final int number;
  final LocalizedText title;
  final LocalizedText description;

  /// Null when the challenge has no suggested time limit.
  final ChallengeDuration? duration;
  final List<LocalizedText> tips;

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      number: json['number'] as int,
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
      description: LocalizedText.fromJson(
        json['description'] as Map<String, dynamic>,
      ),
      duration: json['duration'] == null
          ? null
          : ChallengeDuration.fromJson(
              json['duration'] as Map<String, dynamic>,
            ),
      tips: (json['tips'] as List<dynamic>? ?? [])
          .map((tip) => LocalizedText.fromJson(tip as Map<String, dynamic>))
          .toList(),
    );
  }
}
