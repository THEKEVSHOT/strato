import 'package:material_ui/material_ui.dart';

import '../../core/widgets/strato_wordmark.dart';
import '../../data/challenge.dart';
import 'challenge_card.dart';

class ChallengeDetailScreen extends StatelessWidget {
  const ChallengeDetailScreen({super.key, required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const StratoWordmark()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ChallengeCard(challenge: challenge, showTips: true),
      ),
    );
  }
}
