import 'package:material_ui/material_ui.dart';

import '../../data/challenge.dart';
import '../../data/challenge_repository.dart';
import '../../l10n/app_localizations.dart';
import 'challenge_card.dart';
import 'challenge_detail_screen.dart';

class ChallengeListScreen extends StatefulWidget {
  const ChallengeListScreen({super.key, required this.repository});

  final ChallengeRepository repository;

  @override
  State<ChallengeListScreen> createState() => _ChallengeListScreenState();
}

class _ChallengeListScreenState extends State<ChallengeListScreen> {
  late Future<List<Challenge>> _challenges;

  @override
  void initState() {
    super.initState();
    _challenges = widget.repository.load();
  }

  void _retry() => setState(() => _challenges = widget.repository.load());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<Challenge>>(
      future: _challenges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.loadError,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _retry,
                    child: Text(l10n.retryButton.toUpperCase()),
                  ),
                ],
              ),
            ),
          );
        }
        final challenges = snapshot.data;
        if (challenges == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.challengesTitle,
              style: theme.textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.challengesSubtitle(challenges.length),
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            for (final challenge in challenges) ...[
              ChallengeCard(
                challenge: challenge,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChallengeDetailScreen(challenge: challenge),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}
