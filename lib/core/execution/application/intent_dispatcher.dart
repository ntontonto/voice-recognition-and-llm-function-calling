import '../../interpretation/domain/app_intent.dart';
import '../domain/capability_handler.dart';
import '../domain/execution_result.dart';

class IntentDispatcher {
  const IntentDispatcher({required this.handlers});

  final List<CapabilityHandler> handlers;

  ExecutionResult dispatch(AppIntent intent) {
    if (!intent.isSupported) {
      return const ExecutionResult(
        handled: false,
        message: 'Unsupported intent. No action executed.',
      );
    }

    for (final CapabilityHandler handler in handlers) {
      if (handler.capability == intent.capability) {
        return handler.execute(intent);
      }
    }

    return ExecutionResult(
      handled: false,
      message: 'No handler registered for capability "${intent.capability}".',
    );
  }
}
