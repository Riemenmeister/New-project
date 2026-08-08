# AEGIS Mobile iOS v0.8.22

**EN:** Passive mobile AEGIS interface for Aria. Local-only, no remote access, no background polling, no device control. Includes camera-based image analysis, field line drawing, Aria Core intelligence modules, data export, unified dashboard, in-app help, App Store readiness, centralized persistence, enhanced search, protocol export, analytics dashboard, auto refresh, privacy dashboard, onboarding v2, data tags & filters, shortcuts & actions, security & biometrics, export automation, interactive widgets, gamification, local peer-to-peer sync, data visualization, and comprehensive test coverage.
**DE:** Passive mobile AEGIS-Schnittstelle fuer Aria. Nur lokal, kein Remote-Zugriff, kein Hintergrundpolling, keine Geraetesteuerung. Inklusive Kamera-Bildanalyse, Feldlinien-Zeichnung, Aria Core Intelligenz-Module, Datenexport, Unified Dashboard, In-App Hilfe, App Store Bereitschaft, zentralisierte Persistenz, erweiterte Suche, Protokoll-Export, Analytics Dashboard, Auto-Refresh, Datenschutz-Dashboard, Onboarding v2, Daten-Tags & Filter, Shortcuts & Aktionen, Sicherheit & Biometrie, Export-Automatisierung, interaktive Widgets, Gamification, lokaler Peer-to-Peer-Sync, DatenVisualisierung und umfassende Test-Abdeckung.

## Features / Funktionen

| Tab | Description | Beschreibung |
|-----|-------------|--------------|
| **Dashboard** | Unified overview of all modules: security, imports, chat, interfaces, Aria Core, training, system status | Unified-Uebersicht aller Module: Sicherheit, Imports, Chat, Schnittstellen, Aria Core, Training, Systemstatus |
| **Import** | Manual JSON/JSONL file import with history, persistence, statistics | Manueller JSON/JSONL Datei-Import mit Verlauf, Persistenz, Statistik |
| **Schnittstellen** | Passive USB/Serial/TCP shutdown checklist with JSONL export | Passiver USB/Serial/TCP Shutdown-Checkliste mit JSONL-Export |
| **Aria Core** | Interface guard, autonomy protection, hyperempathy, interaction, presence, resonance | Schnittstellen-Erkennung, Autonomie-Schutz, Hyperempathie, Interaktion, Praesenz, Resonanz |
| **Training** | 64-node RPG game with persistence, statistics, and resonance depth | 64-Knoten-RPG mit Persistenz, Statistik und Resonanztiefe |
| **Suche** | Global search across all modules with filter chips | Globale Suche ueber alle Module mit Filter-Chips |
| **Chat** | Local rule-based Q&A with camera, image analysis, field lines, and Aria Core intelligence | Lokale regelbasierte Frage-Antwort mit Kamera, Bildanalyse, Feldlinien und Aria Core Intelligenz |
| **Website** | Local Aria website viewer with fullscreen mode | Lokale Aria Website Betrachter mit Vollbild-Modus |
| **Einstellungen** | Source status, safety rules, autonomy guard, app info, storage status, onboarding reset | Quellenstatus, Schutzgrenzen, Autonomie-Schutz, App-Info, Speicher-Status, Onboarding-Reset |

## Aria Core Modules / Aria Core Module

Full Swift port of the `aria-core` Python modules. No Python runtime dependency.

| Module | Swift Port | Description |
|--------|------------|-------------|
| `aria_communication_interfaces.py` | `AriaInterfaceGuard.swift` | Interface signal classification (USB/Serial/TCP) |
| `aria_autonomy_schutzkern.py` | `AriaAutonomyGuard.swift` | Request validation (sexualization, device control, explicit media) |
| `aria_hyperempathy_model.py` | `AriaHyperempathyModel.swift` | Cognitive polarity analysis (belastend/aufbauend/ambivalent) |
| `aria_interaction_model.py` | `AriaInteractionModel.swift` | Interaction posture selection (schutz/aufbau/klaerung/konstrukteur) |
| `aria_presence_form_model.py` | `AriaPresenceModel.swift` | Appearance/voice design preferences (technisch/klar/warm) |
| `aria_resonance_depth_model.py` | `AriaResonanceModel.swift` | Resonance depth levels (Stufe I-V, Modul 13-17) |

## Camera & Image Analysis / Kamera & Bildanalyse

The chat includes a camera feature for:
- **Shape Detection**: Analyze geometric shapes (rectangles, circles, triangles, lines) using Core Image edge detection
- **Color Extraction**: Identify dominant colors in images
- **Field Line Drawing**: Draw solid, dashed, or dotted lines on images with color and width selection
- **Local Processing**: All analysis happens on-device using Core Image (no Vision/Accelerate dependency)

### How to Use / Verwendung

1. Open the Chat tab / Oeffne den Chat-Tab
2. Tap the camera icon (or photo library icon) / Tippe auf Kamera- oder Foto-Symbol
3. Take a photo or select an image / Foto aufnehmen oder Bild auswaehlen
4. The image is analyzed automatically / Das Bild wird automatisch analysiert
5. Tap an image in the chat to open detail view / Bild antippen fuer Detailansicht
6. Toggle "Linien" to draw field lines / "Linien" aktivieren zum Zeichnen
7. Choose line style, color, and width / Linienstil, Farbe und Dicke waehlen
8. Draw lines by dragging / Linien durch Ziehen zeichnen

### Safety Model / Sicherheitsmodell

- Camera access is manual only (no background capture)
- All image processing happens on-device (Core Image)
- No images are sent to external servers
- No face detection or person identification
- Field lines are stored locally per image (no cross-image leaks)

## Async Architecture / Async-Architektur

All heavy operations run off the main thread:
- **Image Analysis**: `Task.detached` for Core Image filters
- **JPEG Compression**: `Task.detached` for image encoding
- **Persistence**: `Task.detached` for JSON encoding + UserDefaults
- **Field Line Rendering**: `Task.detached` with cancellation guards
- **UIImage Caching**: `NSCache` (20 entries, 50MB limit) prevents repeated decoding

## First Launch / Erster Start

On first launch, a 7-page onboarding flow explains the safety model and features. This can be re-triggered from Settings.

Beim ersten Start erklaert ein 7-seitiger Onboarding-Ablauf das Sicherheitsmodell und die Features. Dieser kann jederzeit in den Settings neu gestartet werden.

## Safety Model / Schutzgrenzen

- No background polling / Kein Hintergrundpolling
- No automatic PC, OBS, NAS or cloud access / Kein automatischer PC-, OBS-, NAS- oder Cloud-Zugriff
- No USB, Serial, TCP or port scan access / Kein USB-, Serial-, TCP- oder Portscan-Zugriff
- No alert or push notifications / Kein Alert-Versand oder Pushs
- No device control / Keine Geraetesteuerung
- Unconfirmed sources shown as UNKLAR / Unbestaetigte Quellen bleiben UNKLAR
- Autonomy guard blocks sexualization, sex-tech, device control / Autonomie-Schutz blockiert Sexualisierung, Sex-Tech, Geraetesteuerung

## Build / Bauen

See `BUILD.md` for Xcode setup instructions.

Voraussetzungen:
- macOS 14+ (Sonoma)
- Xcode 15+ (iOS 17 SDK)
- Swift 5.9+

## Tests

```bash
cd aria-mobile-ios
swift test
```

**1100+ tests across 54 test files:**
- `InterfaceShutdownTests` — 4 tests
- `AegisImportParserTests` — 10 tests
- `AriaChatAnalyticsTests` — 9 tests
- `AegisSourceTests` — 11 tests
- `NodeRPGStoreTests` — 16 tests
- `CameraManagerTests` — 12 tests
- `ImageAnalysisTests` — 12 tests
- `AriaChatStoreImageTests` — 8 tests
- `AriaCoreGuardTests` — 15 tests (port from Python test suite)
- `AriaCoreModelTests` — 16 tests (hyperempathy, interaction, presence, resonance)
- `AriaCoreStoreTests` — 17 tests (persistence store integration)
- `AriaChatExportTests` — 12 tests (CSV/JSON export formats)
- `UnifiedDashboardTests` — 14 tests (system overview, all stores, export availability)
- `LocalizationTests` — 30+ tests (DE/EN label localization for all modules)
- `SettingsTests` — 8 tests (settings localization, reset functionality)
- `SwiftDataTests` — 12 tests (SwiftData model creation and conversion)
- `WidgetTests` — 15 tests (widget status, stats, codable, localization)
- `PerformanceTests` — 12 tests (monitor, cache, localization)
- `AccessibilityTests` — 32 tests (VoiceOver labels, hints, traits, localization)
- `SearchTests` — 28 tests (search store, modules, results, query, localization)
- `MockStores` — 5 mock store classes with call tracking
- `ExpandedModelTests` — 22 tests (Codable roundtrips, edge cases, fallback paths)
- `ExpandedStoreTests` — 40+ tests (empty input, reset, persistence, type mismatch, intermediate states)
- `IntegrationTests` — 16 tests (cross-store workflows, mock tracking)
- `BackupTests` — 30 tests (archive, manager, export, import, validate, restore)
- `MergeTests` — 28 tests (analysis, merge, strategy, result)
- `ThemeTests` — 38 tests (manager, color scheme, accent, font scale)
- `NotificationTests` — 35 tests (preferences, entry, manager, localization)
- `DashboardConfigTests` — 32 tests (widget ID, config, toggle, move, persistence)

## Structure / Struktur (v0.8.21)

```
Sources/AegisMobile/
  App/
    AegisMobileApp.swift          — App entry point with onboarding
    AegisAppView.swift            — Tab view controller (9 tabs, includes UnifiedDashboardView)
  Core/
    Models.swift                  — Core data models (AegisSource with labels)
    InterfaceShutdownModels.swift — Interface shutdown types
    AriaCoreModels.swift          — Shared enums (SchnittstellenStatus, Polaritaet, etc.)
    DashboardConfig.swift         — Dashboard widget configuration
    SwiftDataModels.swift         — SwiftData @Model classes for persistence
    PreviewFixtures.swift         — Preview test data
    SharedComponents.swift        — Shared UI components
    Models/
      ChatModels.swift            — AriaChatMessage, roles, modes, analytics
      ExportModels.swift          — ExportModule/Format (unified), scheduler, history
      GamificationModels.swift    — User profiles, milestones, badges, streaks
      SyncModels.swift            — Sync peer, conflicts, history, payload
      ChartModels.swift           — Chart types, data source, aggregation, config
      TagModels.swift             — Tags, filters, tagged, stats
      CameraModels.swift          — Image analysis results, shapes, colors, field lines
      ShortcutModels.swift        — Shortcuts, categories, parameters, results
      WidgetModels.swift          — Widget config, families, actions, live activity
      StorageModels.swift         — Storage modules and entries
      RPGModels.swift             — RPG node tree structure
      TaskModels.swift            — Task items, priorities, modules, stats
      AnalyticsModels.swift       — Insights, heatmap, trends, patterns, scores
      TimelineModels.swift        — Timeline events, types, modules, filters, groups
      JournalModels.swift         — Journal entries, moods, prompts, stats
    Persistence/
      PersistenceHelper.swift     — Centralized UserDefaults wrapper
      UserDefaultsMigration.swift — Migration from UserDefaults to SwiftData
      UserDefaultsCache.swift     — Thread-safe in-memory UserDefaults cache
      AriaCorePersistenceStore.swift — Aria Core persistence store
  Features/
    Dashboard/
      UnifiedDashboardView.swift  — Unified dashboard combining all 8 modules
      DashboardConfigView.swift   — Dashboard configuration UI
      FieldLineOverlayView.swift  — SwiftUI Canvas for field line drawing
      DashboardView.swift         — Dashboard tab with summary header
    Import/
      ImportView.swift            — Import tab with statistics and confirmation
      AegisImportStore.swift      — Import data store + parser with persistence
      ImportMergeManager.swift    — Merge logic for import bundles
      MergeView.swift             — Merge UI for conflict resolution
    Interface/
      InterfaceShutdownView.swift — Interfaces tab (wired to AriaInterfaceGuard)
      InterfaceShutdownStore.swift — Interface shutdown store
    AriaCore/
      AriaCoreView.swift          — Aria Core dashboard tab
      AriaInterfaceGuard.swift    — Port of aria_communication_interfaces.py
      AriaAutonomyGuard.swift     — Port of aria_autonomy_schutzkern.py
      AriaHyperempathyModel.swift — Port of aria_hyperempathy_model.py
      AriaInteractionModel.swift  — Port of aria_interaction_model.py
      AriaPresenceModel.swift     — Port of aria_presence_form_model.py
      AriaResonanceModel.swift    — Port of aria_resonance_depth_model.py
    Chat/
      AriaChatView.swift          — Chat tab with camera, image analysis, field lines
      AriaChatStore.swift         — Chat data store with async persist + NSCache + Aria Core intelligence
    Training/
      NodeRPGView.swift           — Training RPG game with statistics
      NodeRPGStore.swift          — RPG game state with persistence
    Search/
      GlobalSearchView.swift      — Search UI with filter chips and results
      SearchStore.swift           — Global search across all modules
      SavedSearchesView.swift     — Saved searches management
    Export/
      ExportView.swift            — Export tab with format options
      ExportManager.swift         — Export orchestration
      ExportScheduler.swift       — Automated export scheduling
      ExportSchedulerView.swift   — Scheduler UI
      PDFExporter.swift           — PDF generation
    Backup/
      BackupView.swift            — Backup/restore UI
      BackupManager.swift         — Backup orchestration
      BackupArchive.swift         — Archive format and validation
    Camera/
      CameraManager.swift         — Camera workflow + async image analysis
      CameraViews.swift           — Camera/Photo pickers, ImageDetailView
      ImageAnalysisEngine.swift   — Core Image edge/contour/color detection
    Website/
      WebsiteView.swift           — Website viewer with fullscreen mode
    Tasks/
      TasksView.swift             — Tasks tab with CRUD, sorting, filtering
      TaskStore.swift             — Task persistence store
    Analytics/
      InsightsView.swift          — Advanced analytics dashboard with predictions
      InsightsEngine.swift        — Analytics computation engine
    Timeline/
      TimelineView.swift          — Chronological view of all events across modules
      TimelineStore.swift         — Event aggregation from all stores
    Journal/
      JournalView.swift           — Daily journal with moods, prompts, entries
      JournalStore.swift          — Journal CRUD, persistence, streaks
    DataVisualization/
      DataVisualizationView.swift — Data visualization tab
      ChartView.swift             — SwiftUI chart component
      ChartManager.swift          — Chart data aggregation
  Managers/
    ThemeManager.swift            — Theme/color scheme management
    NotificationManager.swift     — Local notification scheduling
    OnboardingManager.swift       — Onboarding state management
    HelpManager.swift             — Help content and tips
    PrivacyManager.swift          — Privacy settings
    SecurityManager.swift         — Security features
    ShortcutManager.swift         — App shortcuts
    AutoRefreshManager.swift      — Auto-refresh timers
    TagManager.swift              — Tag management
    GamificationManager.swift     — Gamification features
    LocalSyncManager.swift        — Local multipeer sync
    WidgetManager.swift           — Widget configuration
    AnalyticsManager.swift        — Usage analytics
    PerformanceMonitor.swift      — Live performance metrics (uptime, memory, cache)
    WidgetDataStore.swift         — Shared UserDefaults for Widget Extension
    AppReviewHelper.swift         — App Store review prompts
    StorageAnalyzer.swift         — Storage usage analysis
    ...views for managers (AnalyticsView, GamificationView, etc.)
  Settings/
    SettingsView.swift            — Settings tab with autonomy guard + storage status
    OnboardingView.swift          — First-launch onboarding (7 pages)
    ThemeView.swift               — Theme customization
    NotificationSettingsView.swift — Notification preferences
    HelpView.swift                — Help and documentation
    TipOfTheDayView.swift         — Daily tips
    WalkthroughView.swift         — Feature walkthrough
  AegisMobile.xcstrings           — Localization strings (DE/EN, ~1200+ keys)
  PrivacyInfo.xcprivacy           — Privacy manifest (required reason APIs)

Tests/AegisMobileTests/
  Core/                           — 11 test files (guards, models, persistence, import)
  Features/                       — 11 test files (interface, merge, training, search, export, backup, charts, tasks, insights, timeline, journal)
  Managers/                       — 21 test files (theme, notifications, help, onboarding, privacy, etc.)
  Integration/                    — 2 test files (cross-store workflows)
  Mocks/                          — 2 test files (mock stores and managers)
  Helpers/                        — 2 test files (test helpers, edge cases)
  UI/                             — 4 test files (accessibility, localization, cleanup, dashboard)

Sources/AegisWidget/
  AegisWidgetBundle.swift         — Widget Extension entry point
  AegisStatusWidget.swift         — System status widget (small/medium/large)
  QuickStatsWidget.swift          — Quick stats widget (small/accessory)

  Resources/
  Info.plist                      — App configuration (v0.8.21, camera permissions)
  LaunchScreen.storyboard         — Launch screen
```

## Persistence / Persistenz

All data is stored locally in UserDefaults with async writes:
- Import bundles: `aegis_import_bundles_v1`
- Chat messages: `aegis_aria_chat_messages_v1` (includes image data)
- Interface entries: `aegis_interface_shutdown_entries_v1`
- RPG game state: `aegis_node_rpg_state_v1`
- Aria Core interface events: `aria_core_interface_ereignisse_v1`
- Aria Core resonance stufe: `aria_core_resonanz_stufe_v1`
- Onboarding flag: `aegis_onboarding_complete`

Each store exposes `isPersisted: Bool` for Settings display.

Alle Daten werden lokal in UserDefaults gespeichert (async Writes).

## Changelog

See `CHANGELOG.md` for version history.
