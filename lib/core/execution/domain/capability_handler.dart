import '../../interpretation/domain/app_intent.dart';
import 'execution_result.dart';

abstract interface class CapabilityHandler {
  String get capability;

  ExecutionResult execute(AppIntent intent);
}
