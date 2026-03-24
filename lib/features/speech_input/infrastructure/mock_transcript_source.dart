import 'dart:async';

import '../../../core/input/domain/transcript_source.dart';

class MockTranscriptSource implements TranscriptSource {
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  @override
  Stream<String> get transcripts => _controller.stream;

  void emit(String transcript) {
    _controller.add(transcript);
  }

  void dispose() {
    _controller.close();
  }
}
