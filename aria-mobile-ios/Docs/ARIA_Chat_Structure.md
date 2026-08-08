# Aria Chat Structure

Status: iOS SwiftUI local chat shell  
Surface: AEGIS Mobile iOS  
Mode: local, passive, no network

## Purpose

The chat tab gives the user a small place to ask Aria questions.
It is a local conversation shell, not a connected AI runtime.

## Current Behavior

- User messages are stored in `AriaChatStore`.
- The store persists messages in local `UserDefaults`.
- Aria replies with rule-based local response cards.
- Quick prompts cover status, training, import, and safety boundaries.
- A segmented mode selector classifies new questions as `Frei`, `Status`, `Training`, `Import`, or `Schutz`.
- A voice selector shapes replies as `Kurz`, `Ruhig`, `Werkbank`, or `Chronik`.
- User questions are added to a local Circleback strip until they are marked `Erledigt`.
- A local analytics panel summarizes question volume, open Circlebacks, resolved questions, and question-mode mix.
- The status bar mirrors local import state only.
- The toolbar reset action restores the starter message.

## Question Modes

| Mode | Use |
| --- | --- |
| Frei | Local note or uncategorized question |
| Status | Current AEGIS source and host state |
| Training | Node RPG and knot-strengthening guidance |
| Import | Missing local files, source status, and next import action |
| Schutz | Passive boundaries and safety posture |

## Voice Modes

| Voice | Feel |
| --- | --- |
| Kurz | Direct local answer |
| Ruhig | Slower, reassuring readback |
| Werkbank | Practical next-step framing |
| Chronik | Logbook-style trace for later review |

## Circleback Behavior

| Action | Result |
| --- | --- |
| Send a question | Adds the user question as an open local Circleback |
| Aufgreifen | Copies the question back into the composer with `Circleback:` |
| Erledigt | Marks the question resolved and keeps the trace in chat history |
| Reset | Clears the local conversation and open Circlebacks |

Circlebacks are local reminders inside the app.
They are not calendar reminders, notifications, background jobs, or external automations.

## Local Analytics

| Metric | Definition |
| --- | --- |
| Fragen | Count of user questions in local chat history |
| Offen | User questions with open Circleback state |
| Erledigt | User questions marked resolved |
| Frage-Puls | Distribution across `Frei`, `Status`, `Training`, `Import`, and `Schutz` |
| Next local action | Rule-based suggestion from the dominant question mode |

The analytics panel is descriptive only.
It does not query an external analytics source and does not transmit chat data.

## Boundaries

- No network calls.
- No cloud model.
- No background processing.
- No external chat history.
- No claim of autonomous reasoning.

## Future Upgrade Path

The shell can later be connected to a consciously approved local knowledge layer or model adapter.
Until then, it works as a safe question pad and local guidance surface.
