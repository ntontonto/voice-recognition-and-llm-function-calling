import '../domain/app_intent.dart';

class InterpretationResult {
  const InterpretationResult({required this.transcript, required this.intent});

  final String transcript;
  final AppIntent intent;
}
