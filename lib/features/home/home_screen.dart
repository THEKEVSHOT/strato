import 'package:material_ui/material_ui.dart';

import '../../data/challenge.dart';
import '../../data/challenge_repository.dart';
import '../../l10n/app_localizations.dart';
import '../challenges/challenge_card.dart';
import '../challenges/challenge_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final ChallengeRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Challenge? _current;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // The app always opens on a challenge, never an empty screen.
    _pickRandom();
  }

  Future<void> _pickRandom() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final challenge = await widget.repository.random(
        excludingId: _current?.id,
      );
      if (!mounted) return;
      setState(() => _current = challenge);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final current = _current;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.homeTitle,
                    style: theme.textTheme.displayLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.homeSubtitle,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  if (current == null)
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_failed)
                      Text(
                        l10n.loadError,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      )
                    else
                      const SizedBox.shrink()
                  else
                    ChallengeCard(
                      challenge: current,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ChallengeDetailScreen(challenge: current),
                        ),
                      ),
                    ),
                  if (_failed && current != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.loadError,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _loading ? null : _pickRandom,
                    icon: const Icon(Icons.shuffle),
                    label: Text(
                      (current == null
                              ? l10n.randomButton
                              : l10n.randomAgainButton)
                          .toUpperCase(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
