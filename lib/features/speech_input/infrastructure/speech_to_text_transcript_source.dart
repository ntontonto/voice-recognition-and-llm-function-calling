import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/input/domain/transcript_source.dart';

class SpeechToTextTranscriptSource extends ChangeNotifier
    implements TranscriptSource {
  SpeechToTextTranscriptSource({SpeechToText? speechToText})
    : _speechToText = speechToText ?? SpeechToText();

  final SpeechToText _speechToText;
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  bool _isInitialized = false;
  bool _isAvailable = false;
  String _lastHeardWords = '';
  String _lastFinalTranscript = '';
  String _lastStatus = 'idle';
  String _lastError = 'none';

  @override
  Stream<String> get transcripts => _controller.stream;

  bool get isInitialized => _isInitialized;

  bool get isAvailable => _isAvailable;

  bool get isListening => _speechToText.isListening;

  String get lastHeardWords => _lastHeardWords;

  String get lastStatus => _lastStatus;

  String get lastError => _lastError;

  Future<bool> initialize() async {
    if (_isInitialized) {
      return _isAvailable;
    }

    _isAvailable = await _speechToText.initialize(
      onStatus: _handleStatus,
      onError: _handleError,
      debugLogging: kDebugMode,
    );
    _isInitialized = true;
    notifyListeners();
    return _isAvailable;
  }

  Future<bool> startListening({String localeId = 'ja_JP'}) async {
    final bool available = await initialize();
    if (!available) {
      _lastError = 'Speech recognition is not available on this device.';
      notifyListeners();
      return false;
    }

    if (_speechToText.isListening) {
      return true;
    }

    _lastHeardWords = '';
    await _speechToText.listen(
      onResult: _handleResult,
      localeId: localeId,
      listenFor: const Duration(seconds: 20),
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(partialResults: true),
    );
    notifyListeners();
    return true;
  }

  Future<void> stopListening() async {
    if (!_speechToText.isListening) {
      return;
    }
    await _speechToText.stop();
    notifyListeners();
  }

  Future<void> cancelListening() async {
    await _speechToText.cancel();
    notifyListeners();
  }

  void _handleResult(SpeechRecognitionResult result) {
    final String recognizedWords = result.recognizedWords.trim();
    _lastHeardWords = recognizedWords;
    if (result.finalResult &&
        recognizedWords.isNotEmpty &&
        recognizedWords != _lastFinalTranscript) {
      _lastFinalTranscript = recognizedWords;
      _controller.add(recognizedWords);
    }
    notifyListeners();
  }

  void _handleStatus(String status) {
    _lastStatus = status;
    notifyListeners();
  }

  void _handleError(SpeechRecognitionError error) {
    _lastError = '${error.errorMsg} (permanent: ${error.permanent})';
    notifyListeners();
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }
}
