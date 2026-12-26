# Proposal

## Why

A JSON attribute keeps its configured value when the API adds keys the user did not set, but only in nested objects. Keys added to objects inside an array still count as drift, so `telnyx_ai_assistant` with a `conversation_flow` plans an update on every run.

This change covers no upstream range: it builds on the current pin.

## What Changes

- Arrays in JSON attributes are compared element by element, ignoring keys the API added to their objects. Changed values, removed keys, and added, removed or reordered elements are still drift.

## Capabilities

### New Capabilities
None.

### Modified Capabilities
- `codegen`: server defaults inside JSON arrays.

## Impact

- `internal/engine`: the JSON comparison, with tests; a changelog entry.
- Every JSON attribute that holds an array of objects. No schema change.
