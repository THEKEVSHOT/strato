import 'package:material_ui/material_ui.dart';

import '../../data/challenge.dart';
import '../../l10n/app_localizations.dart';
import 'challenge_card.dart';

class ChallengeDetailScreen extends StatelessWidget {
  const ChallengeDetailScreen({super.key, required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ChallengeCard(challenge: challenge, showTips: true),
      ),
    );
  }
}
