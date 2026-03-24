import '../../../core/execution/domain/capability_handler.dart';
import '../../../core/execution/domain/execution_result.dart';
import '../../../core/interpretation/domain/app_intent.dart';
import '../application/timer_controller.dart';

class TimerCapabilityHandler implements CapabilityHandler {
  TimerCapabilityHandler({required this.controller});

  final TimerController controller;

  @override
  String get capability => 'timer';

  @override
  ExecutionResult execute(AppIntent intent) {
    switch (intent.action) {
      case 'set':
        final int durationSeconds =
            intent.arguments['durationSeconds'] as int? ?? 0;
        final String? label = intent.arguments['label'] as String?;
        if (durationSeconds <= 0) {
          controller.rejectInvalidDuration();
          return const ExecutionResult(
            handled: false,
            message: 'Rejected invalid timer duration.',
          );
        }
        controller.start(durationSeconds, label: label);
        return ExecutionResult(
          handled: true,
          message: label == null
              ? 'Started timer for ${durationSeconds}s.'
              : 'Started "$label" timer for ${durationSeconds}s.',
        );
      case 'stop':
        controller.stop('Timer stopped from command.');
        return const ExecutionResult(
          handled: true,
          message: 'Timer stopped from command.',
        );
      case 'status':
        controller.reportStatus();
        return ExecutionResult(handled: true, message: controller.lastEvent);
      default:
        return ExecutionResult(
          handled: false,
          message: 'Unsupported timer action "${intent.action}".',
        );
    }
  }
}
