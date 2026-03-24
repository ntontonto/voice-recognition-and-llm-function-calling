import 'package:flutter/material.dart';

import 'core/execution/application/intent_dispatcher.dart';
import 'core/execution/domain/capability_handler.dart';
import 'core/execution/domain/execution_result.dart';
import 'core/interpretation/application/intent_interpreter.dart';
import 'core/interpretation/application/interpretation_result.dart';
import 'core/interpretation/domain/app_intent.dart';
import 'core/interpretation/domain/intent_parser.dart';
import 'features/speech_input/infrastructure/mock_transcript_source.dart';
import 'features/speech_input/infrastructure/speech_to_text_transcript_source.dart';
import 'features/timer/application/timer_controller.dart';
import 'features/timer/integration/timer_capability_handler.dart';
import 'features/timer/integration/timer_intent_parser.dart';

void main() {
  runApp(const VoiceTimerLabApp());
}

class VoiceTimerLabApp extends StatelessWidget {
  const VoiceTimerLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Timer Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F1E8),
      ),
      home: const VoiceTimerLabPage(),
    );
  }
}

class VoiceTimerLabPage extends StatefulWidget {
  const VoiceTimerLabPage({super.key});

  @override
  State<VoiceTimerLabPage> createState() => _VoiceTimerLabPageState();
}

class _VoiceTimerLabPageState extends State<VoiceTimerLabPage> {
  final TextEditingController _inputController = TextEditingController(
    text: '5分タイマーかけて',
  );
  final TimerController _timerController = TimerController();
  final MockTranscriptSource _mockTranscriptSource = MockTranscriptSource();
  final SpeechToTextTranscriptSource _speechTranscriptSource =
      SpeechToTextTranscriptSource();
  late final IntentInterpreter _interpreter = IntentInterpreter(
    parsers: <IntentParser>[TimerIntentParser()],
  );
  late final IntentDispatcher _dispatcher = IntentDispatcher(
    handlers: <CapabilityHandler>[
      TimerCapabilityHandler(controller: _timerController),
    ],
  );

  AppIntent? _lastIntent;
  InterpretationResult? _lastInterpretation;
  ExecutionResult? _lastExecution;
  String _lastTranscript = '5分タイマーかけて';
  String _activeInputSource = 'mock';

  static const List<String> _examples = <String>[
    '5分タイマーかけて',
    '10秒はかって',
    '1時間20分セットして',
    'タイマー止めて',
    '残り時間教えて',
    'カップ麺用に3分タイマーかけて',
    '20分後に知らせて',
  ];

  @override
  void initState() {
    super.initState();
    _mockTranscriptSource.transcripts.listen(
      (String transcript) => _resolveTranscript(transcript, source: 'mock'),
    );
    _speechTranscriptSource.transcripts.listen(
      (String transcript) =>
          _resolveTranscript(transcript, source: 'speech_to_text'),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _timerController.dispose();
    _mockTranscriptSource.dispose();
    _speechTranscriptSource.dispose();
    super.dispose();
  }

  void _submitTranscript([String? transcript]) {
    final String resolvedTranscript = (transcript ?? _inputController.text)
        .trim();
    if (resolvedTranscript.isEmpty) {
      return;
    }

    _mockTranscriptSource.emit(resolvedTranscript);
  }

  Future<void> _initializeSpeech() async {
    await _speechTranscriptSource.initialize();
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _toggleSpeechListening() async {
    if (_speechTranscriptSource.isListening) {
      await _speechTranscriptSource.stopListening();
    } else {
      await _speechTranscriptSource.startListening();
    }
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _cancelSpeechListening() async {
    await _speechTranscriptSource.cancelListening();
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _resolveTranscript(
    String transcript, {
    required String source,
  }) async {
    final InterpretationResult interpretation = _interpreter.interpret(
      transcript,
    );
    final ExecutionResult execution = _dispatcher.dispatch(
      interpretation.intent,
    );
    if (!mounted) {
      return;
    }

    setState(() {
      _lastTranscript = interpretation.transcript;
      _lastInterpretation = interpretation;
      _lastIntent = interpretation.intent;
      _lastExecution = execution;
      _inputController.text = interpretation.transcript;
      _activeInputSource = source;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Timer Lab'),
        backgroundColor: const Color(0xFFE7E0CF),
      ),
      body: AnimatedBuilder(
        animation: _timerController,
        builder: (BuildContext context, Widget? child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Desktop-first verification for Japanese voice timer control.',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 20),
                    _Panel(
                      title: 'Mock transcription input',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          TextField(
                            controller: _inputController,
                            minLines: 1,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: '例: 5分タイマーかけて',
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: _submitTranscript,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _examples.map((String example) {
                              return ActionChip(
                                label: Text(example),
                                onPressed: () => _submitTranscript(example),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _submitTranscript,
                            child: const Text('Parse and execute'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: 'Speech input',
                      child: AnimatedBuilder(
                        animation: _speechTranscriptSource,
                        builder: (BuildContext context, Widget? child) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'speech_enabled: ${_speechTranscriptSource.isAvailable}',
                              ),
                              Text(
                                'speech_initialized: ${_speechTranscriptSource.isInitialized}',
                              ),
                              Text(
                                'speech_listening: ${_speechTranscriptSource.isListening}',
                              ),
                              Text(
                                'speech_status: ${_speechTranscriptSource.lastStatus}',
                              ),
                              Text(
                                'speech_error: ${_speechTranscriptSource.lastError}',
                              ),
                              Text(
                                'latest_partial: ${_speechTranscriptSource.lastHeardWords.isEmpty ? 'n/a' : _speechTranscriptSource.lastHeardWords}',
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: <Widget>[
                                  OutlinedButton(
                                    onPressed: _initializeSpeech,
                                    child: const Text('Initialize speech'),
                                  ),
                                  FilledButton.icon(
                                    onPressed: _toggleSpeechListening,
                                    icon: Icon(
                                      _speechTranscriptSource.isListening
                                          ? Icons.stop_circle_outlined
                                          : Icons.mic_none,
                                    ),
                                    label: Text(
                                      _speechTranscriptSource.isListening
                                          ? 'Stop listening'
                                          : 'Start listening',
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _cancelSpeechListening,
                                    child: const Text('Cancel session'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Only final recognition results are executed as timer commands.',
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: 'Latest transcript',
                      child: Text(_lastTranscript),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: 'Input pipeline',
                      child: _PipelineSummary(
                        result: _lastInterpretation,
                        execution: _lastExecution,
                        inputSource: _activeInputSource,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: 'Resolved intent',
                      child: _IntentSummary(intent: _lastIntent),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: 'Timer state',
                      child: _TimerStateSummary(controller: _timerController),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _IntentSummary extends StatelessWidget {
  const _IntentSummary({required this.intent});

  final AppIntent? intent;

  @override
  Widget build(BuildContext context) {
    if (intent == null) {
      return const Text('No intent resolved yet.');
    }

    final AppIntent resolved = intent!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'capability: ${resolved.isSupported ? resolved.capability : 'n/a'}',
        ),
        Text('action: ${resolved.isSupported ? resolved.action : 'n/a'}'),
        Text('source: ${resolved.source.name}'),
        Text('confidence: ${resolved.confidence.toStringAsFixed(2)}'),
        Text(
          'arguments: ${resolved.arguments.isEmpty ? 'n/a' : resolved.arguments}',
        ),
        Text('note: ${resolved.note}'),
      ],
    );
  }
}

class _PipelineSummary extends StatelessWidget {
  const _PipelineSummary({
    required this.result,
    required this.execution,
    required this.inputSource,
  });

  final InterpretationResult? result;
  final ExecutionResult? execution;
  final String inputSource;

  @override
  Widget build(BuildContext context) {
    if (result == null) {
      return const Text('No transcript has been interpreted yet.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('transcript_source: $inputSource'),
        const Text('interpreter_path: rule-based parsers'),
        Text('intent_supported: ${result!.intent.isSupported}'),
        Text('execution_handled: ${execution?.handled ?? false}'),
        Text('execution_message: ${execution?.message ?? 'n/a'}'),
      ],
    );
  }
}

class _TimerStateSummary extends StatelessWidget {
  const _TimerStateSummary({required this.controller});

  final TimerController controller;

  @override
  Widget build(BuildContext context) {
    final String status = controller.isRunning ? 'running' : 'idle';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('status: $status'),
        Text('remaining: ${controller.formattedRemaining}'),
        Text('last event: ${controller.lastEvent}'),
      ],
    );
  }
}
