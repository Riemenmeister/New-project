# Swift Static Checks - 2026-07-03

Status: Windows-statischer Check, kein Xcode-Build

## Grund

Auf dem aktuellen Windows-System sind `swift` und Xcode nicht verfuegbar. Deshalb kann der iOS-Code hier nicht gebaut oder gerendert werden.

## Gepruefter Stand

- `InterfaceShutdownModels.swift` enthaelt einen separaten `InterfaceShutdownAnalyticsPayload`.
- Die JSONL-CodingKeys verwenden die Contract-Feldnamen:
  - `software_getrennt`
  - `port_freigegeben`
  - `os_zugriff_frei`
  - `physisch_getrennt`
  - `lokale_daten_lesbar`
  - `tooling_fehlfrei`
  - `fehler_oder_unklar`
- `InterfaceShutdownStore.swift` erzeugt `analyticsJSONL` aus gespeicherten lokalen Eintraegen.
- `InterfaceShutdownView.swift` zeigt den JSONL-Text an und bietet einen `ShareLink`.
- `Package.swift` enthaelt den Test-Target `AegisMobileTests`.
- `Tests/AegisMobileTests/InterfaceShutdownTests.swift` prueft Statusfolge, Fault-Override, Trimming und Contract-CodingKeys.
- `.github/workflows/aegis-mobile-ios-tests.yml` definiert einen macOS-CI-Gate fuer `swift test`.

## Nicht Geprueft

- Swift-Compiler.
- Xcode Preview.
- Simulator.
- Visuelle Layout-QA auf iPhone/iPad.

## Naechster macOS-Check

```bash
cd aria-mobile-ios
swift test
```

GitHub Actions:

```text
aria-mobile-ios/.github/workflows/aegis-mobile-ios-tests.yml
```

Erwartete Testfaelle:

- `testDraftStatusProgression`
- `testFaultOverridesManualConfirmation`
- `testEntryTrimsToolAndNotes`
- `testAnalyticsPayloadUsesContractFieldNames`

Oder in Xcode:

1. Swift Package oeffnen.
2. `AegisAppView` previewen.
3. Tab `Schnittstellen` pruefen.
4. Protokoll speichern.
5. JSONL-Export anzeigen/teilen.
