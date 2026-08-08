# BUILD.md — AEGIS Mobile iOS

Voraussetzungen:
- macOS 14+ (Sonoma oder neuer)
- Xcode 16+ (mit iOS 17 SDK oder neuer)
- Swift 6.0+

## Schritt 1: Xcode-Projekt erstellen

1. Xcode oeffnen
2. File > New > Project
3. iOS > App waehlen
4. Product Name: `AegisMobile`
5. Organization Identifier: `local.aegis`
6. Interface: SwiftUI
7. Storage: None
8. Tests aktivieren
9. Projekt speichern

## Schritt 2: Swift Package hinzufuegen

1. File > Add Package Dependencies
2. Lokalen Pfad waehlen: `aria-mobile-ios/`
3. Package waehlen: `AegisMobile`
4. Target: `AegisMobile` hinzufuegen

## Schritt 3: App-Entry-Punkt ersetzen

In `AegisMobileApp.swift` (im Xcode-Projekt):

```swift
import SwiftUI
import AegisMobile

@main
struct AegisMobileApp: App {
    var body: some Scene {
        WindowGroup {
            AegisAppView()
        }
    }
}
```

Oder den `AegisMobileApp` aus dem Package direkt als Entry-Punkt verwenden.

## Schritt 4: Resources kopieren

1. `Resources/Info.plist` ins Xcode-Projekt ziehen
2. `Resources/LaunchScreen.storyboard` ins Xcode-Projekt ziehen
3. Im Target > Build Settings > Info.plist Verbindung setzen
4. `aria-website/` Dateien als Bundle-Resource hinzufuegen:
   - `index.html`
   - `styles.css`
   - `assets/aria-logo.png`
   - In einen `Website` Ordner im App-Bundle legen

**Wichtig:** Die `Info.plist` enthaelt bereits `NSCameraUsageDescription` und `NSPhotoLibraryUsageDescription` fuer die Kamera-Integration.

## Schritt 5: App-Icon

1. Assets.xcassets oeffnen
2. AppIcon > New iOS App Icon waehlen
3. Icon-Bild hinzufuegen (1024x1024 PNG)

Oder: Assets.xcassets > AppIcon > Contents.json anpassen.

## Schritt 6: Build & Run

1. Zielgerät oder Simulator waehlen
2. Cmd + R zum Starten

### Physisches iPhone / Smartphone-Gate

Die lokale SwiftPM-Implementierung enthaelt eine kompakte iPhone-Navigation. Auf `horizontalSizeClass == .compact` zeigt die App nur Dashboard, Visualisierung, Chat, Werkzeuge und Settings direkt in der Tab-Leiste; alle weiteren Module bleiben ueber den Werkzeuge-Hub erreichbar.

Fuer eine echte Installation auf einem iPhone:

1. iPhone entsperren und per USB oder vertrauenswuerdigem Netzwerk mit dem Mac verbinden.
2. In Xcode das physische iPhone als Run-Destination auswaehlen.
3. Im App-Target unter Signing & Capabilities ein gueltiges Team setzen.
4. `AegisMobile.entitlements`, `Resources/Info.plist`, `Resources/LaunchScreen.storyboard`, `AegisMobile.xcstrings` und `PrivacyInfo.xcprivacy` im Zielprojekt pruefen.
5. Cmd + R ausfuehren und die App auf dem iPhone starten.
6. Auf dem iPhone pruefen:
   - kompakte Tab-Leiste zeigt Dashboard, Visualisierung, Chat, Werkzeuge und Settings;
   - Werkzeuge-Hub oeffnet die uebrigen Module;
   - Visualisierung zeigt lokale Diagramme, Herkunftsnotiz, Werte-Zusammenfassung und Fallback-Hinweise;
   - keine Runtime-Freigabe fuer Netzwerk, Sensorik, Kamera, Fotos oder Sync annehmen, bevor die jeweilige iOS-Berechtigung sichtbar angefragt und fachlich freigegeben wurde.

## Schritt 7: Tests

```bash
cd aria-mobile-ios
swift test
```

Oder in Xcode: Cmd + U

Erwartete Testfaelle (1240+ Tests, 59 Dateien in 7 Ordner):
- `InterfaceShutdownTests` — 16 Tests
- `AegisImportParserTests` — 10 Tests
- `AriaChatAnalyticsTests` — 9 Tests
- `AegisSourceTests` — 11 Tests
- `NodeRPGStoreTests` — 16 Tests
- `CameraManagerTests` — 12 Tests
- `ImageAnalysisTests` — 12 Tests
- `AriaChatStoreImageTests` — 8 Tests
- `AriaCoreGuardTests` — 15 Tests (port from Python test suite)
- `AriaCoreModelTests` — 16 Tests (hyperempathy, interaction, presence, resonance)
- `AriaCoreStoreTests` — 17 Tests (persistence store integration)
- `AriaChatExportTests` — 12 Tests (CSV/JSON export formats)
- `UnifiedDashboardTests` — 14 Tests (system overview, all stores, export availability)
- `LocalizationTests` — 30+ Tests (DE/EN label localization for all modules)
- `SettingsTests` — 8 Tests (settings localization and reset functionality)
- `SwiftDataTests` — 12 Tests (SwiftData model creation and conversion)
- `WidgetTests` — 15 Tests (widget status, stats, codable, localization)
- `PerformanceTests` — 12 Tests (monitor, cache, localization)
- `AccessibilityTests` — 32 Tests (VoiceOver labels, hints, traits, localization)
- `SearchTests` — 28 Tests (search store, modules, results, query, localization)
- `MockStores` — 5 Mock-Klassen mit Call-Tracking
- `ExpandedModelTests` — 22 Tests (Codable roundtrips, edge cases, fallback paths)
- `ExpandedStoreTests` — 40+ Tests (empty input, reset, persistence, type mismatch, intermediate states)
- `IntegrationTests` — 16 Tests (cross-store workflows, mock tracking)
- `BackupTests` — 30 Tests (archive, manager, export, import, validate, restore)
- `MergeTests` — 28 Tests (analysis, merge, strategy, result)
- `ThemeTests` — 38 Tests (manager, color scheme, accent, font scale)
- `NotificationTests` — 35 Tests (preferences, entry, manager, localization)
- `DashboardConfigTests` — 32 Tests (widget ID, config, toggle, move, persistence)
- `HapticManagerTests` — 5 Tests (default state, toggle, enum mapping)
- `ExportFixesTests` — 4 Tests (tags CSV/JSON, PDF validation)

## Aria Core Integration

Die Aria Core Module sind vollstaendig als Swift portiert. Kein Python-Runtime noetig.

Portierte Python-Module:
- `aria_communication_interfaces.py` → `AriaInterfaceGuard.swift`
- `aria_autonomy_schutzkern.py` → `AriaAutonomyGuard.swift`
- `aria_hyperempathy_model.py` → `AriaHyperempathyModel.swift`
- `aria_interaction_model.py` → `AriaInteractionModel.swift`
- `aria_presence_form_model.py` → `AriaPresenceModel.swift`
- `aria_resonance_depth_model.py` → `AriaResonanceModel.swift`

Tests portiert aus `aria-core/tests/test_communication_interfaces.py`.

## Lokalisierung

Die App unterstuetzt Deutsch (DE) und Englisch (EN) via `AegisMobile.xcstrings`.

- Alle UI-Labels nutzen `String(localized:)` fuer automatische Lokalisierung
- Enum `rawValue` bleibt unveraendert fuer Persistenz-Kompatibilitaet
- Enum `label` computed properties fuer UI-Darstellung
- ~220 lokalisierte Schluessel fuer Tabs, Core-Module, Chat, Schnittstellen, Onboarding, Widgets
- `LocalizationTests` validiert alle Schluessel

## Performance

Performance-Optimierungen und Monitoring:

- **CIContext Sharing**: Shared `CIContext` fuer Core Image Filter (spart ~30% bei aufeinanderfolgenden Analysen)
- **NSCache Tracking**: `AriaChatMessage` erfasst Cache-Treffer/Verfehlungen
- **UserDefaultsCache**: Thread-sicherer In-Memory Cache mit NSLock-Schutz
- **PerformanceMonitor**: Live-Metriken fuer Uptime, Speicher, Cache-Quote
- **Settings Performance-Sektion**: Zeigt alle Metriken im Debug-Bereich

## CI/CD

GitHub Actions Workflow:
```
.github/workflows/aegis-mobile-ios-tests.yml
```

Laeuft auf `macos-latest` mit `swift test`.

## Troubleshooting

### Package wird nicht erkannt
- Pruefe ob `Package.swift` im Root des Ordners liegt
- Xcode > File > Packages > Reset Package Caches

### Website-Tab zeigt Fehler
- Pruefe ob `aria-website/` Dateien im App-Bundle liegen
- Pfad: `Bundle.main.url(forResource: "aria-website", withExtension: nil, subdirectory: "Website")`

### Tests schlagen fehl
- Pruefe Swift-Version: `swift --version`
- Die Tests nutzen das Swift-Testing-Framework; verwende Xcode 16+/Swift 6.0+.
- Pruefe ob alle Imports korrekt sind
- `swift package resolve` ausfuehren

### Aria Core Module kompiliert nicht
- Pruefe ob alle Enums in `AriaCoreModels.swift` vorhanden sind
- Stelle sicher, dass alle `Sendable`-Konformitaeten eingehalten werden
- `swift build` im `aria-mobile-ios` Verzeichnis ausfuehren
