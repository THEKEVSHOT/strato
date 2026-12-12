import 'package:material_ui/material_ui.dart';

import '../../core/theme/strato_theme.dart';
import '../../data/challenge.dart';
import '../../l10n/app_localizations.dart';

String? durationLabel(AppLocalizations l10n, ChallengeDuration? duration) {
  if (duration == null) return null;
  return switch (duration.unit) {
    DurationUnit.minutes => l10n.durationMinutes(duration.value),
    DurationUnit.hours => l10n.durationHours(duration.value),
    DurationUnit.days => l10n.durationDays(duration.value),
  };
}

/// Flat, hairline-bordered card presenting one challenge. Used in the random
/// view, the catalogue list and (with [showTips]) the detail screen.
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    super.key,
    required this.challenge,
    this.onTap,
    this.showTips = false,
  });

  final Challenge challenge;
  final VoidCallback? onTap;
  final bool showTips;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.stratoTokens;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    final meta = [
      l10n.challengeNumber(challenge.number),
      ?durationLabel(l10n, challenge.duration),
    ].join('  ·  ');

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      meta.toUpperCase(),
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                  if (onTap != null)
                    Icon(Icons.arrow_outward, size: 16, color: tokens.muted),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                challenge.title.resolve(locale).toUpperCase(),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                challenge.description.resolve(locale),
                style: theme.textTheme.bodyLarge,
              ),
              if (showTips && challenge.tips.isNotEmpty) ...[
                const SizedBox(height: 24),
                Divider(color: tokens.hairline),
                const SizedBox(height: 16),
                Text(l10n.tipsLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                for (final tip in challenge.tips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('—  ', style: theme.textTheme.bodyLarge),
                        Expanded(
                          child: Text(
                            tip.resolve(locale),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
