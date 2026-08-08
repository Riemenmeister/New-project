# ARCHITECTURE.md — AEGIS Mobile iOS

## Overview

AEGIS Mobile is a passive iOS interface for the Aria project. It visualizes locally imported monitoring data, provides tools for documenting interface shutdowns, includes camera-based image analysis with field line drawing, and integrates the Aria Core intelligence modules (full Swift port of the Python `aria-core` modules). The app never initiates network connections, scans ports, or controls devices.

## Design Principles

1. **Local Only** — All data stays on device. No network, no cloud, no sync.
2. **Passive Display** — The app shows data; it never generates or modifies external state.
3. **Manual Verification** — All safety-critical actions require explicit user confirmation.
4. **Transparent State** — UNKLAR (unknown) is the default for unconfirmed data.
5. **Async-First** — Heavy computation runs off the main thread via `Task.detached`.
6. **Aria Core Integration** — Python modules ported to Swift for zero runtime dependency.

## Architecture (v0.8.28)

```
┌─────────────────────────────────────────────────────────────────────┐
│  App/                                                               │
│  ├─ AegisMobileApp (Entry Point)                                    │
│  └─ AegisAppView (TabView, 9 tabs)                                 │
├─────────────────────────────────────────────────────────────────────┤
│  Core/                              │  Features/                     │
│  ├─ Models.swift                    │  ├─ Dashboard/                 │
│  ├─ InterfaceShutdownModels.swift   │  │  ├─ UnifiedDashboardView    │
│  ├─ AriaCoreModels.swift            │  │  ├─ DashboardConfigView     │
│  ├─ DashboardConfig.swift           │  │  ├─ FieldLineOverlayView    │
│  ├─ SwiftDataModels.swift           │  │  └─ DashboardView           │
│  ├─ PreviewFixtures.swift           │  ├─ Import/                    │
│  ├─ SharedComponents.swift          │  │  ├─ ImportView              │
│  │                                  │  │  ├─ AegisImportStore        │
│  Core/Models/ (11 files)            │  │  ├─ ImportMergeManager      │
│  ├─ ChatModels.swift                │  │  └─ MergeView               │
│  ├─ ExportModels.swift              │  ├─ Interface/                 │
│  ├─ GamificationModels.swift        │  │  ├─ InterfaceShutdownView   │
│  ├─ SyncModels.swift                │  │  └─ InterfaceShutdownStore  │
│  ├─ ChartModels.swift               │  ├─ AriaCore/                  │
│  ├─ TagModels.swift                 │  │  ├─ AriaCoreView            │
│  ├─ CameraModels.swift              │  │  ├─ AriaInterfaceGuard      │
│  ├─ ShortcutModels.swift            │  │  ├─ AriaAutonomyGuard       │
│  ├─ WidgetModels.swift              │  │  ├─ AriaHyperempathyModel   │
│  ├─ StorageModels.swift             │  │  ├─ AriaInteractionModel    │
│  └─ RPGModels.swift                 │  │  ├─ AriaPresenceModel       │
│                                      │  │  └─ AriaResonanceModel     │
│  Core/Persistence/                   │  ├─ Chat/                      │
│  ├─ PersistenceHelper.swift          │  │  ├─ AriaChatView            │
│  ├─ UserDefaultsMigration.swift      │  │  └─ AriaChatStore           │
│  ├─ UserDefaultsCache.swift          │  ├─ Training/                  │
│  └─ AriaCorePersistenceStore.swift   │  │  ├─ NodeRPGView            │
│                                      │  │  └─ NodeRPGStore           │
│  Core/Intents/                        │  ├─ Search/                    │
│  ├─ AppIntentDefinitions.swift       │  │  ├─ GlobalSearchView        │
│                                      │  │  ├─ SearchStore             │
│  Managers/ (32 files)                │  │  └─ SavedSearchesView       │
│  ├─ ThemeManager.swift               │  │  ├─ GlobalSearchView        │
│  ├─ NotificationManager.swift        │  │  ├─ SearchStore             │
│  ├─ OnboardingManager.swift          │  │  └─ SavedSearchesView       │
│  ├─ HelpManager.swift                │  ├─ Tasks/                      │
│  ├─ PrivacyManager.swift             │  │  ├─ TasksView                │
│  ├─ SecurityManager.swift            │  │  └─ TaskStore                │
│  ├─ ShortcutManager.swift            │  ├─ Analytics/                   │
│  ├─ AutoRefreshManager.swift         │  │  ├─ InsightsView             │
│  ├─ TagManager.swift                 │  │  └─ InsightsEngine           │
│  ├─ GamificationManager.swift        │  ├─ Timeline/                    │
│  ├─ LocalSyncManager.swift           │  │  ├─ TimelineView             │
│  ├─ WidgetManager.swift              │  │  └─ TimelineStore            │
│  ├─ AnalyticsManager.swift           │  ├─ Export/                     │
│  ├─ AnalyticsManager.swift           │  │  └─ BackupArchive           │
│  ├─ PerformanceMonitor.swift         │  ├─ Camera/                    │
│  ├─ WidgetDataStore.swift            │  │  ├─ CameraManager           │
│  ├─ AppReviewHelper.swift            │  │  ├─ CameraViews             │
│  └─ + 16 manager view files          │  │  └─ ImageAnalysisEngine     │
│                                      │  ├─ Website/                   │
│  Settings/ (7 files)                 │  │  └─ WebsiteView             │
│  ├─ SettingsView.swift               │  ├─ DataVisualization/          │
│  ├─ OnboardingView.swift             │  │  ├─ DataVisualizationView    │
│  ├─ ThemeView.swift                  │  │  ├─ ChartView                │
│  ├─ NotificationSettingsView.swift   │  │  └─ ChartManager             │
│  ├─ HelpView.swift                   │  └─────────────────────────────│
│  ├─ TipOfTheDayView.swift            │
│  └─ WalkthroughView.swift            │
└─────────────────────────────────────────────────────────────────────┘
```

## Data Flow

```
User imports file → ImportView → AegisImportStore.importText()
  → AegisImportParser.parse() → AegisImportBundle
  → Async persist to UserDefaults → Available across all views

User creates interface entry → InterfaceShutdownView → InterfaceShutdownStore.saveDraft()
  → InterfaceShutdownEntry(draft:) → Async persist to UserDefaults
  → AriaInterfaceGuard.classifySignal() → SchnittstellenErgebnis
  → Analytics JSONL export available via ShareLink

User sends chat message → AriaChatView → AriaChatStore.send()
  → AriaInteractionModel.waehleInteraktion() → InteraktionsAntwort
  → Local rule-based reply → Async persist to UserDefaults
  → Circleback tracking available

User checks safety → AriaCoreStore.checkAutonomy() → SchutzErgebnis
  → AriaAutonomyGuard.pruefeAnfrage() → blockieren/umlenken/erlaubt
  → Displayed in SettingsView

User analyzes signal → AriaCoreStore.analyzeSignal() → HyperempathieAnalyse
  → AriaHyperempathyModel.analysiereSignal() → Polaritaet
  → Displayed in AriaCoreView

User takes photo → CameraPicker → CameraManager.selectedImage
  → onChange triggers async analyzeCurrentImage()
  → Task.detached { ImageAnalysisEngine.analyze() } → Core Image processing
  → Result sent via AriaChatStore.sendImage()
  → JPEG compression in Task.detached off main thread
  → Async persist to UserDefaults

User draws field lines → FieldLineOverlayView → DragGesture
  → FieldLine added → rerenderImage() in Task.detached
  → ImageAnalysisEngine.applyFieldLines() → Canvas rendering
  → Result displayed in ImageDetailView

User exports chat → AriaChatView toolbar menu → ShareLink
  → AriaChatStore.csvExport / .jsonExport → String
  → iOS Share Sheet → CSV or JSON file

User exports imports → ImportView export section → ShareLink
  → AegisImportStore.hostsCSVExport / .alertsCSVExport / .jsonExport → String
  → iOS Share Sheet → CSV or JSON file

User creates task → TasksView → TaskStore.createTask()
  → TaskItem(title:priority:dueDate:) → Async persist to UserDefaults
  → Available in Tasks tab and Dashboard widget

User completes task → TasksView → TaskStore.toggleComplete()
  → TaskItem.isCompleted = true → completedAt = Date()
  → Async persist to UserDefaults

User views insights → InsightsView → InsightsEngine.generateInsights()
  → Aggregates data from all stores → [Insight]
  → Computes heatmap, trends, task analytics, usage patterns
  → Overall score with category breakdown

User views timeline → TimelineView → TimelineStore.buildEvents()
  → Aggregates timestamped events from all stores → [TimelineEvent]
  → Groups by day, applies filters, sorts chronologically
  → Displays stats and filtered event list
```

## Key Types

### Aria Core Models (Swift Port of Python Modules)

#### AriaInterfaceGuard.swift
- `pruefeSchnittstelle()` — Classify communication interface signals (USB/Serial/TCP)
- `ereignisAusDict()` — Parse passive event payloads
- `parseEereignisseJSONL()` — Parse JSONL interface events
- `analysiereEreignisse()` — Local aggregate counts
- `erstelleMarkdownReport()` — Render markdown analytics report
- Ported from `aria-core/modules/aria_communication_interfaces.py`

#### AriaAutonomyGuard.swift
- `pruefeAnfrage()` — Evaluate requests against Aria's passive protection rules
- Blocks sexualization, sex-tech, device control
- Redirects explicit media, device control
- Ported from `aria-core/modules/aria_autonomy_schutzkern.py`

#### AriaHyperempathyModel.swift
- `analysiereSignal()` — Classify human signals without attributing feelings
- Polarity: belastend/aufbauend/ambivalent/unklar
- Ported from `aria-core/modules/aria_hyperempathy_model.py`

#### AriaInteractionModel.swift
- `waehleInteraktion()` — Select interaction posture
- Modes: schutz/aufbau/klaerung/konstrukteur
- Ported from `aria-core/modules/aria_interaction_model.py`

#### AriaPresenceModel.swift
- `entwerfePraesenz()` — Design appearance/voice preferences
- Tones: technisch/klar/warm
- Ported from `aria-core/modules/aria_presence_form_model.py`

#### AriaResonanceModel.swift
- `beschreibeStufe()` — Describe resonance depth levels (I-V)
- Modules 13-17 with safety rules
- Ported from `aria-core/modules/aria_resonance_depth_model.py`

### CameraManager.swift
- `@Observable @MainActor` class
- Manages camera/photo library selection
- `analyzeCurrentImage()` — async, uses `Task.detached` for Core Image
- `applyFieldLines()` — async, renders field lines on images
- `ImageAnalysisResult` — edges, contours, shapes, colors, summary
- `FieldLine` — start/end points, color, width, style (solid/dashed/dotted)

### ImageAnalysisEngine.swift
- `Sendable` struct, pure functions
- `analyze()` — Core Image edge detection, shape analysis, color extraction
- `applyFieldLines()` — UIGraphicsImageRenderer with line styles
- No MainActor isolation — safe for `Task.detached`

### AriaChatStore.swift
- `@Observable @MainActor` class
- `sendImage()` — JPEG compression in `Task.detached`, then appends on MainActor
- `NSCache` for UIImage decoding (20 entries, 50MB limit)
- Rule-based local replies by question mode and voice mode
- Uses `AriaAutonomyGuard.pruefeAnfrage()` for safety questions
- Uses `AriaInteractionModel.waehleInteraktion()` for free questions
- Circleback tracking (open/resolved)

### AriaCoreStore.swift
- `@Observable @MainActor` class
- Interface event persistence
- Resonance stufe persistence
- All 6 Aria Core module accessors
- `isPersisted` computed property for Settings display

### AriaCoreModels.swift
- `SchnittstellenStatus` — bereit/pruefen/stoppen/halten/bestaetigt
- `Verbindungstyp` — USB/Serial/TCP/Laufwerk/Unklar
- `SchutzEntscheidung` — erlaubt/umlenken/blockieren
- `Polaritaet` — aufbauend/belastend/ambivalent/unklar
- `Interaktionsmodus` — konstrukteur/schutz/klaerung/aufbau
- `PraesenzTon` — ruhig/klar/warm/technisch/ungeklaert
- `ResonanzStufeKey` — I/II/III/IV/V

## Async Patterns

### Task.detached for Heavy Work
```swift
// Image analysis (CPU-intensive Core Image filters)
let result = await Task.detached {
    analyzer.analyze(image: image)
}.value

// JPEG compression (can take 50-200ms on large images)
Task.detached { @Sendable in
    let data = image.jpegData(compressionQuality: 0.8)
    // ... append to messages on MainActor
}

// Persistence (JSON encoding)
Task.detached { @Sendable in
    guard let data = try? JSONEncoder().encode(snapshot) else {
        print("[AegisMobile] WARNING: ...")
        return
    }
    UserDefaults.standard.set(data, forKey: key)
}
```

### Cancellation Guards
```swift
// In onChange handler
imageAnalysisTask = Task { @MainActor in
    await cameraManager.analyzeCurrentImage()
    guard !Task.isCancelled else { return }
    chat.sendImage(newImage, analysis: analysis, voice: voice)
}

// In render tasks
renderTask = Task.detached {
    let result = analyzer.applyFieldLines(to: img, lines: lines)
    guard !Task.isCancelled else { return }
    await MainActor.run { renderedImage = result }
}
```

### UIImage Caching
```swift
private static let imageCache: NSCache<NSString, UIImage> = {
    let cache = NSCache<NSString, UIImage>()
    cache.countLimit = 20
    cache.totalCostLimit = 50 * 1024 * 1024  // 50MB
    return cache
}()
```

## Safety Model

The app enforces safety through:

1. **No internet access** — No URLSession to external servers, no cloud sync
2. **No hardware APIs** — No ExternalAccessory, no CoreBluetooth
3. **No background modes** — No UIBackgroundModes in Info.plist
4. **No push notifications** — No APNS registration
5. **File importer only** — User must explicitly select files
6. **Security-scoped access** — Proper startAccessingSecurityScopedResource()
7. **UNKLAR default** — Unconfirmed data always shows as unknown
8. **Camera permission** — Manual only, checked via AVCaptureDevice.authorizationStatus
9. **Aria Core autonomy guard** — Blocks sexualization, sex-tech, device control
10. **Aria Core interface guard** — Classifies signals without touching hardware
11. **Local-only sync** — Multipeer Connectivity for local device sync (not internet)

## Persistence Strategy

All data uses UserDefaults with async `Task.detached` writes, centralized via `PersistenceHelper`:

| Key | Type | Purpose |
|-----|------|---------|
| `aegis_import_bundles_v1` | `[AegisImportBundle]` | Imported AEGIS data |
| `aegis_aria_chat_messages_v1` | `[AriaChatMessage]` | Chat history with images |
| `aegis_interface_shutdown_entries_v1` | `[InterfaceShutdownEntry]` | Interface shutdown logs |
| `aegis_node_rpg_state_v1` | `NodeRPGStore.SaveState` | RPG game state |
| `aria_core_interface_ereignisse_v1` | `[SchnittstellenEreignis]` | Aria Core interface events |
| `aria_core_resonanz_stufe_v1` | `ResonanzStufeKey` | Selected resonance level |
| `aegis_onboarding_complete` | `Bool` | Onboarding completion flag |

Each store exposes `isPersisted: Bool` for Settings display.

## Persistence Layer

```
PersistenceHelper (centralized UserDefaults wrapper)
  ├─ UserDefaultsCache (thread-safe in-memory cache, NSLock)
  ├─ UserDefaultsMigration (migrate old keys to SwiftData)
  └─ AriaCorePersistenceStore (Aria Core data persistence)
```

## Testing

**1100+ tests across 59 test files in 7 folders:**

```
Tests/AegisMobileTests/
  Core/       — 12 files: guards, models, persistence, import parser, sources, migration
  Features/   — 11 files: interface, merge, training, search, export, backup, charts, tasks, insights, timeline, journal
  Managers/   — 23 files: theme, notifications, help, onboarding, privacy, security, storage, widget data, etc.
  Integration/— 2 files: cross-store workflows
  Mocks/      — 2 files: mock stores and managers
  Helpers/    — 2 files: test helpers, edge cases
  UI/         — 4 files: accessibility, localization, cleanup, dashboard
```

## Future Considerations

- SwiftData migration for complex queries
- Full Xcode project integration (currently requires manual Xcode setup)
- Multi-window support on iPad
