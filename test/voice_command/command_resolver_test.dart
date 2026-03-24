import 'package:flutter_test/flutter_test.dart';
import 'package:voice_recognition_and_llm_function_calling/core/execution/application/intent_dispatcher.dart';
import 'package:voice_recognition_and_llm_function_calling/core/execution/domain/capability_handler.dart';
import 'package:voice_recognition_and_llm_function_calling/core/interpretation/application/intent_interpreter.dart';
import 'package:voice_recognition_and_llm_function_calling/core/interpretation/domain/intent_parser.dart';
import 'package:voice_recognition_and_llm_function_calling/features/timer/application/timer_controller.dart';
import 'package:voice_recognition_and_llm_function_calling/features/timer/integration/timer_capability_handler.dart';
import 'package:voice_recognition_and_llm_function_calling/features/timer/integration/timer_intent_parser.dart';

void main() {
  test('interprets explicit timer utterance with rule parser', () {
    final IntentInterpreter interpreter = IntentInterpreter(
      parsers: <IntentParser>[TimerIntentParser()],
    );
    final result = interpreter.interpret('5分タイマーかけて');

    expect(result.intent.capability, 'timer');
    expect(result.intent.action, 'set');
    expect(result.intent.source.name, 'ruleBased');
  });

  test('dispatches timer intent to the registered capability handler', () {
    final IntentInterpreter interpreter = IntentInterpreter(
      parsers: <IntentParser>[TimerIntentParser()],
    );
    final TimerController controller = TimerController();
    addTearDown(controller.dispose);
    final IntentDispatcher dispatcher = IntentDispatcher(
      handlers: <CapabilityHandler>[
        TimerCapabilityHandler(controller: controller),
      ],
    );
    final interpretation = interpreter.interpret('5分タイマーかけて');
    final execution = dispatcher.dispatch(interpretation.intent);

    expect(execution.handled, isTrue);
    expect(controller.isRunning, isTrue);
    expect(controller.lastEvent, 'Started timer for 300s.');
  });
}
