# Architecture

## Objective

Validate a desktop-first Flutter architecture for Japanese voice-driven app control while keeping execution deterministic and feature implementations injectable.

## End-to-End Flow

```text
speech_to_text output
  -> utterance normalization
  -> intent interpreter
       -> capability-specific rule parsers
  -> app intent
  -> intent dispatcher
  -> capability handler
  -> UI state
```

## Why This Split

- Speech recognition and capability execution are platform concerns.
- Intent interpretation should stay isolated from feature execution.
- The dispatcher should depend on abstract capability handlers, not on feature controllers directly.
- Feature-specific validation should live inside each capability.

## First Desktop Scope

### Inputs

- Manual text input
- Mock transcription input

### Supported actions

- `set_timer`
- `stop_timer`
- `get_status`

### Supported time expressions

- `10秒`
- `5分`
- `1時間20分`

### Example utterances

- `5分タイマーかけて`
- `10秒はかって`
- `1時間20分セットして`
- `タイマー止めて`
- `残り時間教えて`

## Layer Design

### `core/input/domain`

- transcript source contract

### `core/interpretation/domain`

- app intent model
- parser contracts

### `core/interpretation/application`

- interpreter orchestration

### `core/execution/domain`

- capability handler contracts
- execution result model

### `core/execution/application`

- intent dispatch use case

### `features/timer/domain`

- timer state model

### `features/timer/application`

- timer controller
- countdown lifecycle

### `features/timer/integration`

- timer-specific intent parser
- timer capability handler

### `features/timer/presentation`

- desktop verification screen
- transcription log
- command preview
- timer status display

## Runtime Strategy

### Rule-based interpretation

Use a rule-based parser for the common Japanese patterns because:

- latency is lower
- behavior is easier to test
- timer phrases are structurally simple

### Capability injection

Dispatch app intents only through registered handlers:

- capabilities can be added without changing the input pipeline
- feature execution stays deterministic
- validation rules stay close to each feature

## Safety Rules

- Never let raw transcripts mutate app state directly.
- Accept only validated intents with known capability and action names.
- Reject invalid or incomplete feature arguments inside the handler.
- Surface parser confidence and dispatch status in the UI.

## Verification Plan

### Step 1

Manual text input drives the parser and timer engine.

### Step 2

Add golden-style parser tests for fixed Japanese utterances.

### Step 3

Bridge existing speech-to-text output into the same pipeline.

### Step 4

Add another capability behind the same dispatcher contract.

## Current Prototype Status

- `MockTranscriptSource` stands in for `speech_to_text` output.
- `IntentInterpreter` orchestrates rule-based capability parsers.
- `IntentDispatcher` routes supported intents to injected capability handlers.
