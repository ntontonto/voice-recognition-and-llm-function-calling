import '../../../core/interpretation/domain/app_intent.dart';
import '../../../core/interpretation/domain/intent_parser.dart';

class TimerIntentParser implements IntentParser {
  @override
  AppIntent? parse(String input) {
    final String normalized = _normalize(input);
    if (normalized.isEmpty) {
      return const AppIntent.unsupported(
        source: IntentSource.ruleBased,
        note: 'Empty input.',
      );
    }

    if (_containsAny(normalized, _stopKeywords)) {
      return const AppIntent(
        capability: 'timer',
        action: 'stop',
        source: IntentSource.ruleBased,
        confidence: 0.98,
        note: 'Matched stop keyword.',
      );
    }

    if (_containsAny(normalized, _statusKeywords)) {
      return const AppIntent(
        capability: 'timer',
        action: 'status',
        source: IntentSource.ruleBased,
        confidence: 0.92,
        note: 'Matched status keyword.',
      );
    }

    final int durationSeconds = _extractDurationSeconds(normalized);
    if (durationSeconds > 0) {
      final bool explicitTimerIntent =
          _containsAny(normalized, _setTimerKeywords) ||
          _containsAny(normalized, _timerContextKeywords);
      return AppIntent(
        capability: 'timer',
        action: 'set',
        source: IntentSource.ruleBased,
        confidence: explicitTimerIntent ? 0.97 : 0.80,
        note: explicitTimerIntent
            ? 'Duration and timer intent matched.'
            : 'Duration matched without explicit timer keyword.',
        arguments: <String, Object?>{
          'durationSeconds': durationSeconds,
          'label': _extractLabel(normalized),
        },
      );
    }

    return const AppIntent.unsupported(
      source: IntentSource.ruleBased,
      note: 'No timer intent matched.',
    );
  }

  String _normalize(String input) {
    return input.replaceAll(RegExp(r'\s+'), '').trim().toLowerCase();
  }

  int _extractDurationSeconds(String normalized) {
    final int hours = _extractUnit(normalized, '時間');
    final int minutes = _extractUnit(normalized, '分');
    final int seconds = _extractUnit(normalized, '秒');
    return (hours * 3600) + (minutes * 60) + seconds;
  }

  int _extractUnit(String input, String unit) {
    final RegExpMatch? match = RegExp('([0-9]+)$unit').firstMatch(input);
    return match == null ? 0 : int.parse(match.group(1)!);
  }

  String? _extractLabel(String normalized) {
    final RegExpMatch? match = RegExp(r'(.+?)用に').firstMatch(normalized);
    if (match == null) {
      return null;
    }

    final String label = match.group(1)!;
    if (label.isEmpty || label.length > 20) {
      return null;
    }
    return label;
  }

  bool _containsAny(String input, List<String> keywords) {
    return keywords.any(input.contains);
  }
}

const List<String> _setTimerKeywords = <String>[
  'タイマー',
  'セット',
  'かけて',
  '測って',
  'はかって',
];

const List<String> _timerContextKeywords = <String>['後に', '知らせて', '鳴らして'];

const List<String> _stopKeywords = <String>[
  '止めて',
  'とめて',
  '停止',
  'ストップ',
  'キャンセル',
];

const List<String> _statusKeywords = <String>[
  '残り',
  '何分',
  'どれくらい',
  '状況',
  '状態',
  '教えて',
];
