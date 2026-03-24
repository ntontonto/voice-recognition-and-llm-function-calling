# Intent Schema

## Principle

Execution is controlled by a small, deterministic app intent schema. Parsers may propose intents, but the app only dispatches validated schema instances to registered capability handlers.

## Envelope

```json
{
  "capability": "timer",
  "action": "set",
  "arguments": {
    "durationSeconds": 300,
    "label": "カップ麺"
  },
  "confidence": 0.98,
  "source": "rule_based"
}
```

Rules:

- `capability` is required.
- `action` is required.
- `arguments` may be empty, but must remain structured.
- `source` indicates the parser family that produced the intent.

## Timer Capability

### `timer.set`

```json
{
  "capability": "timer",
  "action": "set",
  "arguments": {
    "durationSeconds": 300,
    "label": "カップ麺"
  },
  "confidence": 0.98,
  "source": "rule_based"
}
```

Rules:

- `arguments.durationSeconds` is required and must be greater than zero.
- `arguments.label` is optional.

### `timer.stop`

```json
{
  "capability": "timer",
  "action": "stop",
  "confidence": 0.95,
  "source": "rule_based"
}
```

### `timer.status`

```json
{
  "capability": "timer",
  "action": "status",
  "confidence": 0.90,
  "source": "rule_based"
}
```

## Rejected Outputs

The application must reject:

- unknown capability names
- unknown actions for a capability
- missing required arguments
- negative or zero durations
- free-form natural language instead of structured intent data

## Validation Notes

- The parser may detect timer intent separately from duration extraction.
- Capability handlers should decode and validate arguments before execution.
- The UI should show parser confidence and dispatch status.
