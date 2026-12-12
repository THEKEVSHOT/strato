import 'package:material_ui/material_ui.dart';

import '../../core/theme/strato_theme.dart';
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
    final retrying = current == null && _failed;
    final swapDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.homeTitle,
                    style: theme.textTheme.displayLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.homeSubtitle,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (current == null)
                  _buildStatus(theme, l10n)
                else
                  AnimatedSwitcher(
                    duration: swapDuration,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.02),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // An outgoing card must not be tapped or announced while
                        // it fades behind the new one.
                        for (final child in previousChildren)
                          ExcludeFocus(
                            child: IgnorePointer(
                              child: ExcludeSemantics(child: child),
                            ),
                          ),
                        ?currentChild,
                      ],
                    ),
                    child: ChallengeCard(
                      key: ValueKey(current.id),
                      challenge: current,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ChallengeDetailScreen(challenge: current),
                        ),
                      ),
                    ),
                  ),
                if (_failed && current != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.loadError,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: context.stratoTokens.hairline),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: FilledButton.icon(
              onPressed: _loading ? null : _pickRandom,
              icon: Icon(retrying ? Icons.refresh : Icons.shuffle),
              label: Text(
                (retrying
                        ? l10n.retryButton
                        : current == null
                        ? l10n.randomButton
                        : l10n.randomAgainButton)
                    .toUpperCase(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatus(ThemeData theme, AppLocalizations l10n) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Semantics(
          liveRegion: true,
          child: Text(
            l10n.loadError,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
