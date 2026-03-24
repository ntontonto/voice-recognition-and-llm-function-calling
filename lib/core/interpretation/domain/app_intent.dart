enum IntentSource { ruleBased }

class AppIntent {
  const AppIntent({
    required this.capability,
    required this.action,
    required this.source,
    required this.confidence,
    required this.note,
    this.arguments = const <String, Object?>{},
  });

  const AppIntent.unsupported({
    required this.source,
    required this.note,
    this.confidence = 0.0,
  }) : capability = '',
       action = '',
       arguments = const <String, Object?>{};

  final String capability;
  final String action;
  final IntentSource source;
  final double confidence;
  final String note;
  final Map<String, Object?> arguments;

  bool get isSupported => capability.isNotEmpty && action.isNotEmpty;
}
