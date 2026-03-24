# Initial Tasks

## Phase 1: Repository foundation

- Add architecture and command schema documents
- Scaffold Flutter desktop app in repository root
- Add feature-oriented folder structure under `lib/`

## Phase 2: Desktop validation

- Build a single verification screen
- Add text input for mock transcription
- Display parsed command and timer state
- Implement timer start, stop, and status flows

## Phase 3: Parsing

- Implement a rule-based Japanese timer parser
- Add parser unit tests with fixed utterance samples
- Define a reusable app intent schema for capability dispatch

## Phase 4: Speech bridge

- Connect existing `speech_to_text` output into the interpreter
- Keep the same command pipeline

## Phase 5: Capability injection

- Add capability handler interfaces for app features
- Inject feature implementations behind the dispatcher
- Validate more capabilities on desktop before mobile
