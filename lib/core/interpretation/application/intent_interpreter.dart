import '../domain/app_intent.dart';
import '../domain/intent_parser.dart';
import 'interpretation_result.dart';

class IntentInterpreter {
  const IntentInterpreter({required this.parsers});

  final List<IntentParser> parsers;

  InterpretationResult interpret(String transcript) {
    for (final IntentParser parser in parsers) {
      final AppIntent? intent = parser.parse(transcript);
      if (intent != null && intent.isSupported) {
        return InterpretationResult(transcript: transcript, intent: intent);
      }
    }

    return InterpretationResult(
      transcript: transcript,
      intent: const AppIntent.unsupported(
        source: IntentSource.ruleBased,
        note: 'No capability matched the utterance.',
      ),
    );
  }
}
