import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import 'challenge.dart';

/// Loads the bundled challenge catalogue (`assets/challenges.json`) once and
/// serves random picks that never repeat the previously shown challenge.
class ChallengeRepository {
  ChallengeRepository({AssetBundle? bundle, Random? random})
    : _bundle = bundle ?? rootBundle,
      _random = random ?? Random();

  static const assetPath = 'assets/challenges.json';

  final AssetBundle _bundle;
  final Random _random;
  List<Challenge>? _cache;

  Future<List<Challenge>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await _bundle.loadString(assetPath);
    return _cache = parse(raw);
  }

  static List<Challenge> parse(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    if (decoded.isEmpty) {
      throw const FormatException('The challenge catalogue is empty');
    }
    final ids = <String>{};
    final numbers = <int>{};
    return decoded.map((item) {
      final challenge = Challenge.fromJson(item as Map<String, dynamic>);
      if (challenge.id.trim().isEmpty || !ids.add(challenge.id)) {
        throw FormatException(
          'Invalid or duplicate challenge ID: ${challenge.id}',
        );
      }
      if (challenge.number <= 0 || !numbers.add(challenge.number)) {
        throw FormatException(
          'Invalid or duplicate challenge number: ${challenge.number}',
        );
      }
      return challenge;
    }).toList();
  }

  Future<Challenge> random({String? excludingId}) async {
    final all = await load();
    final pool = all.where((c) => c.id != excludingId).toList();
    final candidates = pool.isEmpty ? all : pool;
    return candidates[_random.nextInt(candidates.length)];
  }
}
