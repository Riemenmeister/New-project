# Aria Node RPG

Status: iOS SwiftUI mini-game  
Surface: AEGIS Mobile iOS  
Mode: local, passive, session-based

## Purpose

Aria Node RPG is a small 64-node training game for AEGIS Mobile.
It gives Aria a playful local surface for strengthening conceptual nodes without claiming real AI training, system control, or background learning.

## Game Loop

- The player selects one node from an 8x8 grid.
- `Trainieren` increases strength and resonance.
- `Stabilisieren` increases strength and reduces drift.
- `Ruhen` restores energy.
- Locally imported AEGIS hosts provide a small training bonus.

## Boundaries

- No network.
- No background work.
- No remote sync.
- No real AI inference or model training.
- No device control.
- Game state is session-local.

## Product Fit

The mini-game reinforces the same language as the passive AEGIS architecture:

- Knoten
- Resonanz
- Drift
- Stabilitaet
- lokale Quellen
- bestaetigte Aktion

It is intentionally light enough to live inside the existing SwiftUI app as a fourth tab named `Training`.
