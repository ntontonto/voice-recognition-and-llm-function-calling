import 'package:flutter_test/flutter_test.dart';
import 'package:voice_recognition_and_llm_function_calling/features/timer/integration/timer_intent_parser.dart';

void main() {
  final TimerIntentParser parser = TimerIntentParser();

  test('parses minute timer utterance', () {
    final intent = parser.parse('5分タイマーかけて')!;

    expect(intent.capability, 'timer');
    expect(intent.action, 'set');
    expect(intent.arguments['durationSeconds'], 300);
    expect(intent.isSupported, isTrue);
  });

  test('parses mixed hour and minute utterance', () {
    final intent = parser.parse('1時間20分セットして')!;

    expect(intent.action, 'set');
    expect(intent.arguments['durationSeconds'], 4800);
  });

  test('parses stop utterance', () {
    final intent = parser.parse('タイマー止めて')!;

    expect(intent.action, 'stop');
  });

  test('parses status utterance', () {
    final intent = parser.parse('残り時間教えて')!;

    expect(intent.action, 'status');
  });
}
