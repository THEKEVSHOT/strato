import 'dart:ui';

/// A string translated per language code, e.g. `{"en": "...", "es": "..."}`.
/// Challenge content is data, not UI copy, so it is localized here rather
/// than in the ARB files.
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(
      json.map((key, value) => MapEntry(key, value as String)),
    );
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
    return ChallengeDuration(
      value: json['value'] as int,
      unit: switch (json['unit']) {
        'hours' => DurationUnit.hours,
        'days' => DurationUnit.days,
        _ => DurationUnit.minutes,
      },
    );
  }
}

class Challenge {
  const Challenge({
    required this.id,
    required this.number,
    required this.title,
    required this.description,
    required this.tags,
    required this.duration,
    required this.tips,
  });

  final String id;

  /// Stable, human-facing number ("Challenge #3"). Explicit in the catalogue
  /// so reordering the list never renumbers challenges.
  final int number;
  final LocalizedText title;
  final LocalizedText description;

  /// Language-neutral keywords (lowercase, no spaces beyond single words).
  final List<String> tags;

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
      tags: (json['tags'] as List<dynamic>).cast<String>(),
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
