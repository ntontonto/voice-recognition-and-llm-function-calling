# voice-recognition-and-llm-function-calling

Desktop-first experiment for a Flutter app that interprets Japanese voice transcription and dispatches structured app intents to injected capabilities such as a timer.

## Goal

Build a small verification project that proves this pipeline:

1. Speech-to-text produces Japanese text.
2. The app interprets the utterance as a structured app intent.
3. The intent is dispatched to a registered capability handler.
4. The target capability executes locally and updates UI state.

The first milestone runs on PC with Flutter desktop. Mobile validation can come after the rule-based command pipeline is stable.

## Guiding Principles

- Keep capability execution deterministic inside the app.
- Treat voice interpretation as a rule-based parser pipeline.
- Inject app capabilities behind stable interfaces.
- Keep capability-specific validation inside each feature.

## Initial Milestones

### Milestone 1: Desktop text input

- Create a Flutter desktop app.
- Add a manual text input box.
- Parse timer phrases such as `5分タイマー`, `10秒はかって`, `タイマー止めて`.
- Execute timer actions locally and display state.

### Milestone 2: Speech-to-text bridge

- Feed existing `speech_to_text` output into the same parser pipeline.
- Reuse the same command schema and timer engine.

### Milestone 3: Capability expansion

- Keep the same intent pipeline and add more app capabilities.
- Let each capability define its own validation and execution flow.

### Milestone 4: Mobile validation

- Move the verified pipeline to Flutter mobile.
- Measure latency, reliability, and resource usage on-device.

## Planned Structure

See [docs/architecture.md](/Users/kentosaito/Documents/git/voice-recognition-and-llm-function-calling/docs/architecture.md) and [docs/command_schema.md](/Users/kentosaito/Documents/git/voice-recognition-and-llm-function-calling/docs/command_schema.md).

## Status

- Repository initialized
- Architecture documents added
- Flutter desktop scaffold added
- Rule-based intent parsing prototype added
- `speech_to_text` desktop input path added for macOS verification
