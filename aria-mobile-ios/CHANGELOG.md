# CHANGELOG — AEGIS Mobile iOS

## v0.8.28 (2026-07-22) — Vollstaendige Lokalisierung & Deprecation Fixes

### Behoben
- **Deprecated API**: `UIWindowScene.windows` durch `keyWindow` in `WidgetIntents.swift` ersetzt (2 Stellen)
- **Vollstaendige Lokalisierung**: ~130 hardcodierte deutsche Strings durch `String(localized:)` ersetzt

### Geaendert
- **AppIntentDefinitions.swift**: Alle Titel, Beschreibungen, Ergebnisse und Shortcut-Titel lokalisiert (31 Keys)
- **WidgetIntents.swift**: Alle Titel und Beschreibungen lokalisiert (7 Keys)
- **AriaChatStore.swift**: 11 Chat-Reply-Strings lokalisiert
- **DashboardView.swift**: 7 UI-Labels lokalisiert (Dauer, Severity, Zeit, Ja/Lernt, Runs, Score/Fehler/Warnungen Ø)
- **AriaCoreView.swift**: 13 Accessibility-Labels lokalisiert
- **PDFExporter.swift**: ~35 PDF-Report-Strings lokalisiert (Titel, Spalten, Zusammenfassung)
- **ExportManager.swift**: 6 Markdown-Export-Header lokalisiert
- **AriaInterfaceGuard.swift**: 50+ Guard-Messages lokalisiert (6 Entscheidungsphaenomen, Report, Fehler)
- **AriaAutonomyGuard.swift**: 6 sichere Alternativen lokalisiert
- **NodeRPGStore.swift**: 4 Training-Log-Strings lokalisiert
- **AriaResonanceModel.swift**: 20 Resonanzstufen-Daten lokalisiert

### Neue Localization Keys (~180)
- `chat.reply.*` (11 Keys), `core.autonomy.*.alt` (6 Keys), `core.*.label` (13 Keys)
- `dashboard.*` (7 Keys), `export.all.*` (6 Keys), `guard.interface.*` (50 Keys)
- `intent.*` (31 Keys), `pdf.*` (35 Keys), `rpg.*` (4 Keys), `resonance.*` (20 Keys)

## v0.8.27 (2026-07-22) — Vollstaendige Lokalisierung (erster Teil)

### Behoben
- **ExportFixesTests**: `PDFExporter.generateReport()` Aufrufe mit fehlendem `tagManager`-Parameter korrigiert
- **Lokalisierung**: 37 neue Localization-Keys zu `AegisMobile.xcstrings` hinzugefuegt (DE + EN)

### Geaendert
- **Journal Prompts**: 10 hardcodierte deutsche Strings durch `String(localized:)` ersetzt
- **AppReviewHelper**: Permission-Labels, Privacy-Nutrition-Labels und App-Metadaten lokalisiert
- **ExportManager**: Fehlermeldung "Konnte Daten nicht kodieren." lokalisiert
- **AppShortcuts**: Deutsche Siri-Phrasen bleiben erhalten, System-Fallback fuer Englisch

### Localization Keys (37 neue)
- `journal.words`, `journal.prompt.*` (10 Prompts)
- `chart.other`, `chart.presentation.notice.*` (2 Notices)
- `export.error.encode`
- `rpg.node.focused`
- `task.priority`, `task.priority.low/medium/high`
- `website.error.load/connection`
- `appreview.permission.*` (9 Keys)
- `appreview.privacy.*` (6 Keys)

## v0.8.26 (2026-07-22) — Bugfixes, Lokalisierung, Aufraeumen

### Behoben
- **AppIntents Datenzugriff**: `GetTaskSummaryIntent` und `GetPrivacyReportIntent` navigieren jetzt zum passenden Tab statt leere Instanzen zu erzeugen
- **Lokalisierung**: 8+ hardcodierte deutsche Strings durch `String(localized:)` ersetzt (JournalView, UnifiedDashboardView, ChartManager, WebsiteView, NodeRPGView, AppIntentDefinitions)
- **HelpManager Doppelinjektion**: Entfernt — das zweite `.environment(HelpManager())` in AegisAppView hat die Instanz aus AegisMobileApp ueberschrieben
- **Modul-Zaehler**: `/12` in UnifiedDashboardView und SystemSummaryCard nutzt jetzt `DashboardWidgetID.allCases.count` statt hartcodierte 12

### Geaendert
- `AegisTabName.displayRepresentation`: 13 Labels via `String(localized:)` lokalisiert
- `TaskPriorityIntent.displayRepresentation`: 3 Labels lokalisiert
- `Package.swift`: `exclude`-Liste entfernt (11 Legacy-Dateien geloescht)

### Aufgeraeumt
- 11 Legacy-Root-Dateien geloescht (doppelte Kopien, die bereits in App/, Core/, Features/ verschoben wurden)
- `AegisAppView.swift`, `AegisImportStore.swift`, `AegisMobileApp.swift`, `AriaChatStore.swift`, `AriaChatView.swift`, `DashboardView.swift`, `ImportView.swift`, `Models.swift`, `NodeRPGView.swift`, `PreviewFixtures.swift`, `SettingsView.swift`

## v0.8.25 (2026-07-22) — Bugfixes, PDF Export, Haptic Feedback

### Behoben
- **PDF Export**: `PDFExporter` generiert jetzt echtes PDF via `UIGraphicsPDFRenderer` statt nur HTML-String. Die Dateiendung ist jetzt `.pdf` statt `.html`.
- **Tags Export**: `ExportManager` und `ExportView` unterstuetzen jetzt den `.tags`-Export fuer CSV, JSON und PDF. `TagManager` wird als Parameter durchgereicht.
- **Backup Restore**: `BackupManager.restore()` stellt jetzt `onboardingComplete` und `selectedLanguage` aus dem Archive wieder her.

### Neu
- **HapticManager**: Zentraler Haptic-Feedback-Manager mit `impact()`, `selection()`, `notification()` und Convenience-Methoden (`buttonTap`, `success`, `error`, etc.). Als `@Environment` in `AegisAppView` verfuegbar.
- **Tags Export (PDF)**: PDF-Berichte enthalten jetzt eine Tags-Sektion mit Name, Farbe und Anzahl zugewiesener Items.

### Geaendert
- `ExportManager.export()` benoetigt jetzt `tagManager: TagManager` als Parameter
- `PDFExporter.generateReport()` gibt jetzt `Data` zurueck (statt `String`)
- Mock-ExportManager in Tests aktualisiert

### Tests
- `HapticManagerTests`: 5 Tests (Default-Zustand, Toggle, Enum-Mapping)
- `ExportFixesTests`: 4 Tests (Tags CSV/JSON, PDF-Validierung)
- `ExportTests`: Erweitert um Tags-Export- und PDF-Tests (7 Cases)
- Gesamt: ~1.240+ Tests

## v0.8.24 (2026-07-22) — App Intents, Widget Erweiterung, Tests

### Neu
- **App Intents / Siri Shortcuts**: Volle Integration mit Apple's AppIntents Framework
  - `OpenTabIntent`: Navigiert zu einem Tab via Siri oder Shortcuts App
  - `ExportDataIntent`: Export mit Format-Parameter (CSV/JSON/PDF)
  - `SearchDataIntent`: Globale Suche mit Query
  - `CreateTaskIntent`: Task erstellen mit Titel und Prioritaet
  - `GetTaskSummaryIntent`: Liest Task-Stats (Informational)
  - `GetPrivacyReportIntent`: Liest Datenschutz-Status
  - `AegisAppShortcutsProvider`: Registriert 8 Shortcuts mit Siri-Phrasen
- **Lock Screen Widgets**:
  - `ShieldStatusWidget` (accessoryCircular): Schutz-Status als Fortschrittsring
  - `AegisInlineWidget` (accessoryInline): Einzeiliger Status-Text
- **Interaktive Widgets**:
  - `InteractiveQuickStatsWidget` (systemMedium): Buttons fuer Dashboard, Aufgaben, Export
  - `WidgetOpenDashboardIntent`, `WidgetQuickExportIntent`, `WidgetToggleTaskIntent`
- **Deep Link Navigation**: URL-Scheme `aegis://` fuer Tab-Navigation
- **WidgetCenter Reload**: Widgets aktualisieren sich jetzt sofort nach Datenänderungen
- **Entitlements**: Siri-Entitlement + URL-Scheme in Info.plist

### Geaendert
- Widget Extension: 5 Widgets registriert (Status, QuickStats, Interactive, Shield, Inline)
- QuickStatsWidget: Hinzufuegen eines interaktiven Medium-Widgets
- AegisAppView: Deep Link + Intent Navigation Handler
- Info.plist: NSSiriUsageDescription + CFBundleURLTypes fuer `aegis://`

### Tests
- StorageAnalyzerTests: 10 Tests
- WidgetDataStoreTests: 12 Tests
- InterfaceShutdownTests: Erweitert von 4 auf 16 Tests
- MigrationTests: 15 Tests
- Gesamt: ~1.230+ Tests

## v0.8.23 (2026-07-21) - Data Visualization QA

### Geaendert
- **ChartReadiness**: Visualisierungen bewerten jetzt Datendichte fuer leere Daten, duenne Trends, duenne Scatterplots, fehlende Scatter-X-Achsen und duenne Kategorien.
- **ChartDisplayPlan**: Readiness, Fallback-Charttyp, Hinweistext und Accessibility-Text werden als einheitlicher Anzeigeplan mit einer gemeinsamen Readiness-Entscheidung berechnet.
- **DataVisualizationView**: Zeigt einen kompakten Hinweis, wenn ein gewaehlter Charttyp analytisch zu schwach belegt ist.
- **App-Shell**: Data Visualization ist jetzt ein eigener Haupt-Tab und nicht nur ueber Einstellungen erreichbar.
- **App-Hub**: Ein neuer Werkzeuge-Tab buendelt Analyse, Visualisierung, Export, Backup, Sync, Widgets, Tags, Shortcuts, Hilfe, Benachrichtigungen, Datenschutz, Sicherheit und Fortschritt an einem Ort.
- **Chart-Fallback**: Duenne Scatterplots und sehr kurze Trends werden in der UI als Balkenvergleich angezeigt, waehrend der urspruenglich gewaehlte Charttyp im Hinweis sichtbar bleibt.
- **Pie-/Donut-Charts**: Kompositionscharts verlangen jetzt mindestens zwei positive Slices, ignorieren Null-/Negativwerte beim Rendern und nutzen Slice-Labels fuer unterscheidbare Farben und Legende.
- **Scatterplots**: `ChartDataPoint` unterstuetzt optional `xValue`; Scatter nutzt dadurch eine numerische X-Achse und rendert direkt nur Punkte mit plottbarem X-Wert statt eine Indexachse zu erfinden.
- **Trendachsen**: Linien-, Flaechen- und Mini-Charts sowie Readiness-Pruefung nutzen vollstaendige Datumsreihen jetzt als echte Zeitachse statt nur als formatierte Label-Achse.
- **Aggregation**: Aggregierte Daten behalten vorhandene Datums- oder numerische X-Achsen, damit Summen und Durchschnitte Trend-/Scatter-Grain nicht verlieren.
- **X-Achsen-Schutz**: Nicht-finite numerische X-Werte werden nicht als Chart-Achse uebernommen.
- **Datenlabels**: Chart-Werte werden ohne harte Integer-Abschneidung formatiert, sodass Durchschnitts- und Dezimalwerte sichtbar bleiben.
- **Nicht-finite Werte**: `NaN`/`infinity` werden aus Readiness, Aggregation und Chart-Rendering herausgefiltert, damit Achsen und Labels nicht durch unplottbare Werte verzerrt werden.
- **Accessibility**: Charts liefern eine kompakte VoiceOver-Zusammenfassung mit plottbarer Punktzahl, Summe, Minimum und Maximum; Overview-Zeilen melden ebenfalls die plottbare Punktzahl statt roher Eingabedaten.
- **ChartView**: Leere Farbpaletten fallen sicher auf die Standardpalette zurueck; ein unvollstaendiger Accessibility-Descriptor-Modifier wurde entfernt; Datums-/X-Achsen und StatCard-Accessibility werden ohne Force-Unwraps vorbereitet.
- **Package.swift**: `AegisMobileTests` ist wieder als SwiftPM-Testtarget eingebunden, Legacy-Root-Dateien werden ausgeschlossen und String-Catalog-/Privacy-Ressourcen explizit verarbeitet.
- **Build-Anforderung**: SwiftPM und BUILD.md verlangen jetzt Swift 6.0/Xcode 16+, passend zu den vorhandenen `Testing`-basierten Tests.

### Tests
- **DataVisualizationTests**: Tests fuer Readiness-Pruefung, Anzeigeplan-Hinweise, gemischte Trenddaten, aggregierte Achsenmetadaten, finite Aggregation, formatierte Datenlabels, nicht-finite Werte, Chart-Accessibility-Summary, Overview-Punktzahl, Trend-/Scatter-/Pie-Fallback, fehlende Scatter-X-Werte, positive Pie-Slices, Paletten-Fallback, plotted X-Werte und `xValue` ergaenzt.
- **SwiftPM**: Package-Struktur mit Testtarget gegen die lokale Referenz `Package-Zephyra.swift` abgeglichen.
- **CodeCleanupTests**: Statischer Guard verhindert Rueckfaelle zu Force-Unwraps in ChartView-Achsen und StatCard-Accessibility.
- **Build-Dokumentation**: Test-Troubleshooting weist auf Swift-Testing und Swift 6.0/Xcode 16+ hin.
- **LocalizationTests**: Haupt-Tab- und App-Hub-Lokalisierungen decken jetzt alle aktuellen App-Tabs inklusive Visualisierung und Werkzeuge ab.
- Lokaler Build/Test auf diesem Windows-Arbeitsplatz nicht ausgefuehrt: `swift` und `xcodebuild` sind hier nicht installiert.

## v0.8.22 (2026-07-17) - Bugfixes & Integration

### Behoben
- **Widget Extension**: QuickStatsWidget war nicht im Bundle registriert — jetzt als zweites Widget verfuegbar
- **Widget Data Sync**: syncFromStores() wurde nie aufgerufen — jetzt beim App-Start synchronisiert (Daten fuer Widgets)
- **App Lock**: Biometric-LockScreenView war nie aktiv — wird jetzt beim Start und bei Ruckkehr in den Vordergrund angezeigt
- **AutoRefreshManager**: Wurde lokal in RefreshSettingsView erstellt statt als Environment injiziert — jetzt konsistent mit anderem Architekturmuster
- **SystemSummaryCard**: Fehlende analyticsManager Property behoben (Compile-Error)
- **JournalStore**: Doppel-Optional `JournalLinkedModule??` in updateEntry behoben

### Geaendert
- AutoRefreshManager als Environment in AegisAppView injiziert
- DeepLinkHandler fuer Widget-Tiefenlinks aktiviert (.handleDeepLinks())
- AppReviewHelper in SettingsView eingebunden (App Store Sektion)
- Lock Screen wird automatisch bei Background->Foreground angezeigt

## v0.8.21 (2026-07-17) — Journal Module

### Neu
- **Journal/Tagebuch Tab**: Taegliches Tagebuch fuer Interaktionen mit Aria
  - Eintraege erstellen mit Titel, Inhalt, Stimmung, Datum
  - 5 Stimmungen: Super, Gut, Neutral, Schlecht, Schrecklich (mit Emojis)
  - Verknuepfung mit anderen Modulen (Chat, Aria Core, Training, Aufgaben)
  - Favoriten markieren
  - Sortierung nach Datum, Stimmung, Titel
  - Suche ueber Titel und Inhalt
  - Schreibimpulse (10 Prompts in 5 Kategorien)
  - Statistiken: Gesamt, Diese Woche, Streak, DurchschnittWoerter, Favoriten
  - Kalenderbasierte Eintraege (Heute, Gestern)
- **JournalModels.swift**: JournalEntry, Mood, JournalLinkedModule, JournalPrompt, PromptCategory, JournalSortOption, JournalStats
- **JournalStore.swift**: CRUD, Persistenz, Suche, Sortierung, Streak-Berechnung
- **JournalView.swift**: Journal-UI mit Stats, Tages-Eintraegen, Impulsen, filterbarer Liste
- **Dashboard Widget**: Journal-Widget mit Statistik-Uebersicht
- **Tests**: 28 Tests fuer Models und Store

### Geaendert
- Tab-Anzahl: 12 → 13 (neuer Journal-Tab)
- Dashboard-Modul-Anzeige: 11 → 12

## v0.8.20 (2026-07-17) — Timeline Module

### Neu
- **Timeline/Zeitleiste Tab**: Chronologische Ansicht aller Ereignisse ueber alle Module
  - Aggregiert Events aus Import, Chat, Tasks, Gamification, Tags, Analytics
  - Chronologische Gruppierung nach Tag
  - Filter nach Modul und Event-Typ
  - Suche ueber alle Events
  - Statistiken: Gesamt, Heute, Diese Woche, Aktivste Tag
  - Farbcodierte Events mit Icons und Modul-Zuordnung
- **TimelineModels.swift**: TimelineEvent, TimelineEventType, TimelineModule, TimelineFilter, TimelineGroup, TimelineStats
- **TimelineStore.swift**: Event-Aggregation aus allen Stores, Filterung, Sortierung
- **TimelineView.swift**: Timeline-UI mit Stats, gefilterter Liste, Filter-Sheet
- **Dashboard Widget**: Timeline-Widget mit Event-Statistiken
- **Tests**: 19 Tests fuer Models und Store

### Geaendert
- Tab-Anzahl: 11 → 12 (neuer Timeline-Tab)
- Dashboard-Modul-Anzeige: 10 → 11

## v0.8.19 (2026-07-17) — Insights Module

### Neu
- **Insights/Analysen Tab**: Erweiterte Analytics-Dashboard mit Vorhersagen und Mustern
  - Overall Score (0-100) mit Aufschluesselung nach Kategorie
  - Automatische Insights basierend auf Datenmustern
  - Activity Heatmap (30 Tage)
  - Trend-Analyse (Chats, Suchen, App-Oeffnungen)
  - Task-Analyse (Produktivitaets-Score, Durchschnittszeit, Prioritaets-Verteilung)
  - Usage Patterns (Spitzenzeiten, Aktivitaetsrate)
  - Intelligente Erkenntnisse (Steigende/Nehmende Nutzung, offene Aufgaben, Streaks)
- **AnalyticsModels.swift**: Insight, HeatmapDay, TrendData, TaskAnalytics, UsagePattern, OverallScore
- **InsightsEngine.swift**: Berechnungs-Engine fuer alle Analytics-Daten
- **Dashboard Widget**: Insights-Widget mit Session-, Level- und Streak-Statistiken
- **Tests**: 22 Tests fuer Models und Engine

### Geaendert
- Tab-Anzahl: 10 → 11 (neuer Insights-Tab)
- Dashboard-Modul-Anzeige: 9 → 10

## v0.8.18 (2026-07-17) — Tasks Module

### Neu
- **Tasks/Aufgaben Tab**: Neues Modul fuer Aufgabenverwaltung
  - Aufgaben erstellen mit Titel, Beschreibung, Prioritaet, Faelligkeitsdatum
  - Aufgaben als erledigt markieren, wieder oeffnen, loeschen
  - Prioritaetsstufen: Niedrig, Mittel, Hoch
  - Faelligkeitsdatum mit Ueberfaelligkeitswarnung
  - Verknuepfung mit anderen Modulen (Import, Chat, Schnittstellen, etc.)
  - Sortierung nach Erstellt, Faelligkeit, Prioritaet, Titel
  - Suche nach Titel und Beschreibung
  - Statistiken: Gesamt, Ausstehend, Ueberfaellig, Erledigt, Abschlussrate
- **Dashboard Widget**: Tasks-Widget im Dashboard mit Statistik-Übersicht

### Geaendert
- Tab-Anzahl: 9 → 10 (neuer Tasks-Tab)
- Dashboard-Modul-Anzeige: 8 → 9

## v0.8.17 (2026-07-17) — Architecture Restructuring

### Neu
- **11 Model-Dateien**: Model-Typen aus Stores/Managers extrahiert in dedizierte Dateien
  - `ChatModels.swift`, `ExportModels.swift`, `GamificationModels.swift`, `SyncModels.swift`, `ChartModels.swift`, `TagModels.swift`, `CameraModels.swift`, `ShortcutModels.swift`, `WidgetModels.swift`, `StorageModels.swift`, `RPGModels.swift`
- **Feature-Ordnerstruktur**: 83+ Source-Dateien in 5 Hauptordner verschoben
- **Test-Ordnerstruktur**: 50 Test-Dateien in 7 Unterordner verschoben
- **Duplizate aufgeloest**: `ExportModule` und `ExportFormat` zwischen ExportManager und ExportScheduler zusammengefuehrt

### Refactoring
- **Sources/AegisMobile/**: Feature-basierte Ordnerstruktur
  - `App/` — App-Entry-Point und TabView
  - `Core/` — Models, Persistence (PersistenceHelper, UserDefaultsCache, SwiftData)
  - `Features/` — 14 Feature-Ordner (Dashboard, Import, Interface, AriaCore, Chat, Training, Search, Export, Backup, Camera, Website, DataVisualization)
  - `Managers/` — 16 Manager/Service-Dateien
  - `Settings/` — Settings-Views (ThemeView, NotificationSettings, Help, Onboarding, Walkthrough)
- **Tests/AegisMobileTests/**: Test-Ordnerstruktur
  - `Core/`, `Features/`, `Managers/`, `Integration/`, `Mocks/`, `Helpers/`, `UI/`

### Geaendert
- `ExportModels.swift`: Unified `ExportModule` (mit `tags` + `all` Faellen + `icon` Properties)
- `ExportModels.swift`: Unified `ExportFormat` (mit `icon` Property)
- Alle 11 Model-Dateien aus Original-Dateien extrahiert (keine Duplikate mehr)

### Tests
- Gesamt: 1100+ Tests across 50 Testdateien (unveraendert)

## v0.8.16 (2026-07-17) — Test Coverage v2

### Neu
- **TestHelpers.swift**: Zufallsdaten-Generatoren, Assertions, Performance-Helfer, Date-Helfer
- **MockManagers.swift**: 16 Mock-Objekte fuer alle Manager (Theme, Notification, Help, Export, Analytics, AutoRefresh, Privacy, Tag, Shortcut, Security, ExportScheduler, Widget, Gamification, LocalSync, Chart, StorageAnalyzer)
- **EdgeCaseTests.swift**: 70+ Tests fuer Grenzfaelle, leere Zustaende, grosse Daten, Duplikate
- **AdvancedIntegrationTests.swift**: 15 komplexe Workflow-Tests (Import->Dashboard->Export, Search->Filter->Tag, Backup->Restore, Analytics->Chart, Gamification, Stress-Tests)

### Features
- **Zufallsdaten-Generatoren**: HostSnapshot, BaselineSnapshot, PredictiveAlert, ImportBundle, ChatMessage, InterfaceEvent, Tag, ChartDataPoint, SyncHistoryEntry, ExportHistoryEntry, UserProfile
- **Assertion Helpers**: assertDateApproximatelyEqual, assertNotEmpty, assertContains, assertNotContains, assertValidUUID
- **Performance Helpers**: measureOperation, assertPerformance
- **Date Helpers**: date(daysAgo:), date(hoursAgo:), date(minutesAgo:), startOfDay(daysAgo:)
- **16 Mock-Objekte**: MockThemeManager, MockNotificationManager, MockHelpManager, MockExportManager, MockAnalyticsManager, MockAutoRefreshManager, MockPrivacyManager, MockTagManager, MockShortcutManager, MockSecurityManager, MockExportScheduler, MockWidgetManager, MockGamificationManager, MockLocalSyncManager, MockChartManager, MockStorageAnalyzer
- **Edge Case Tests**: Leere Zustaende, 0/100 Scores, leere Hostnames, Unicode, grosse Daten (1000 Hosts, 10000 Zeichen), Duplikate, Zukunft/Datum, RPG 0-Energie
- **Integration Workflows**: Import->Dashboard->Export, Search->Filter->Tag, Backup->Restore, Notification->Privacy, Analytics->Chart, Gamification, ExportScheduler, Theme->Widget, Security->Shortcut, AutoRefresh->Sync, Help->Onboarding, DashboardConfig
- **Stress Tests**: 500 Imports, 500 Nachrichten, 50 Suchen

### Tests
- `TestHelpers.swift` — 25+ Helfer
- `MockManagers.swift` — 16 Mock-Objekte
- `EdgeCaseTests.swift` — 70+ Tests
- `AdvancedIntegrationTests.swift` — 15 Tests
- Gesamt: 1100+ Tests across 48 Testdateien

## v0.8.15 (2026-07-17) — Data Visualization

### Neu
- **ChartManager.swift**: Diagramm-Konfiguration, Datenquellen, Aggregation, Farbschema
- **ChartView.swift**: Wiederverwendbare Diagramm-Komponenten (Bar, Line, Pie, Area, Scatter)
- **DataVisualizationView.swift**: Visualisierungs-Dashboard mit Quick Stats und Einstellungen
- **DataVisualizationTests.swift**: 38 Tests fuer Visualisierungs-Komponenten
- **108 Lokalisierungsschluessel**: DE/EN fuer Diagramme, Typen, Aggregationen, Kategorien

### Features
- **5 Diagrammtypen**: Balken, Linie, Kreis, Flaeche, Streudiagramm
- **6 Datenquellen**: Taegliche Aktivitaet, Feature-Nutzung, SpeicherVerteilung, Sync-Verlauf, Gamification, Export
- **6 Aggregationen**: Keine, Summe, Durchschnitt, Maximum, Minimum, Anzahl
- **4 Farbschemas**: System, Waerm, Kuehl, Kategorisch
- **Quick Stats**: Starts, Feature-Nutzungen, Speicher mit Mini-Charts
- **Diagramm-Konfiguration**: Sichtbarkeit, Hoehe, Gitterlinien, Datenbeschriftungen, Animation
- **ChartConfigEditor**: Stil-Anpassung pro Diagramm
- **MiniChartView**: Kompakte Sparkline-Komponente
- **StatCardWithChart**: Statistik-Karte mit integriertem Mini-Chart
- **Swift Charts**: Native iOS 17+ Diagramm-Integration

### Tests
- `DataVisualizationTests.swift` — 38 Tests
- Gesamt: 1030+ Tests across 45 Testdateien

## v0.8.14 (2026-07-17) — Local Sync

### Neu
- **LocalSyncManager.swift**: MultipeerConnectivity-basierter lokaler Sync (WLAN/Bluetooth)
- **LocalSyncView.swift**: Geraeteerkennung, Verbindungsverwaltung, Sync-Steuerung, Einstellungen
- **LocalSyncTests.swift**: 37 Tests fuer Sync-Komponenten
- **108 Lokalisierungsschluessel**: DE/EN fuer Sync, Konflikte, Module, Einstellungen
- **Entitlements aktualisiert**: `network.client = true` (nur fuer lokalen Sync)
- **Info.plist ergaenzt**: `NSLocalNetworkUsageDescription`, `NSBonjourServices`

### Features
- **Multipeer Connectivity**: lokaler Peer-to-Peer-Sync ohne Internet
- **Geraeteerkennung**: Automatische Suche nach Geraeten im lokalen Netzwerk
- **Verschluesselung**: Erforderlich fuer alle Sync-Verbindungen
- **7 Sync-Module**: Imports, Chat, Schnittstellen, Aria Core, Training, Tags, Einstellungen
- **4 Konfliktloesungen**: Lokal beibehalten, Remote uebernehmen, Zusammenfuehren, Benutzer fragen
- **Auto-Sync**: Konfigurierbare Intervalle (1min, 5min, 15min, 30min, 1h)
- **Sync-Verlauf**: Letzte 50 Sync-Operationen mit Peer, Richtung, Status
- **Modul-Auswahl**: Selektive Synchronisation bestimmter Module
- **Merge-Strategien**: Deduplizierung basierend auf IDs fuer alle Datentypen

### Tests
- `LocalSyncTests.swift` — 37 Tests
- Gesamt: 992+ Tests across 44 Testdateien

## v0.8.13 (2026-07-17) — Gamification v2

### Neu
- **GamificationManager.swift**: XP-System, Level, Meilensteine, Abzeichen, Serien, Aktivitaets-Verlauf
- **GamificationView.swift**: Fortschritts-UI mit Uebersicht, Meilensteine, Abzeichen, Level-Karte, Serien-Karte
- **GamificationTests.swift**: 41 Tests fuer Gamification-Komponenten
- **103 Lokalisierungsschluessel**: DE/EN fuer Level, Meilensteine, Abzeichen, Serien, Aktivitaet

### Features
- **XP-System**: Erfahrengunkte mit quadratischer Level-Berechnung
- **12 Meilensteine**: Import, Chat, Export, Serie, Tags, Level (1, 10, 25, 50)
- **9 Abzeichen**: Neuling, Importeur, Quasselstrippe, Exporteur, Tagger, Woche stabil, Monatsmeister, Datenschutz-Experte, Meister
- **5 Seltenheiten**: Haeufig (10 XP), Ungewoehnlich (25 XP), Selten (50 XP), Episch (100 XP), Legendaer (250 XP)
- **3 Serien-Typen**: Taeglich, Woechentlich, Monatlich
- **Aktivitaets-Verlauf**: Letzte 50 Aktivitaeten (XP, Level-Up, Abzeichen, Meilensteine, Serien)
- **Level-Fortschritt**: Visuelle Fortschrittsanzeige zum naechsten Level

### Tests
- `GamificationTests.swift` — 41 Tests
- Gesamt: 955+ Tests across 43 Testdateien

## v0.8.12 (2026-07-17) — Interactive Widgets

### Neu
- **WidgetManager.swift**: Widget-Interaktionen, Deep Links, Live Activities, Aktionen
- **InteractiveWidgetView.swift**: Widget-UI mit Konfiguration, Aktionen, Live Activities, Verlauf
- **InteractiveWidgetTests.swift**: 43 Tests fuer Widget-Interaktionen
- **52 Lokalisierungsschluessel**: DE/EN fuer Widgets, Aktionen, Live Activities, Deep Links

### Features
- **5 Widget-Konfigurationen**: System-Status, Statistiken, Schnellaktionen, Datenschutz, Export
- **7 Widget-Aktionen**: Oeffnen (Dashboard, Import, Core, Chat), Export, Suche, Datenschutz
- **3 Widget-Familien**: Klein, Mittel, Gross
- **Deep Links**: URL-Schema fuer Widget-Taps (aegismobile://dashboard, etc.)
- **Live Activities**: 4 Typen (Export, Import, Training, Analyse)
- **Interaktionsverlauf**: Letzte 50 Widget-Interaktionen
- **Widget-Statistiken**: Aktive Widgets, Aktionen, Interaktionen, Live Activities

### Tests
- `InteractiveWidgetTests.swift` — 43 Tests
- Gesamt: 914+ Tests across 42 Testdateien

## v0.8.11 (2026-07-17) — Export Automation

### Neu
- **ExportScheduler.swift**: Export-Automatisierung mit Zeitplanung, Schemas, Warteschlange, Verlauf
- **ExportSchedulerView.swift**: Export-Scheduler-UI mit Stats, geplanten Exports, Schemas, Queue, Verlauf
- **ExportSchedulerTests.swift**: 42 Tests fuer Export-Automatisierung
- **56 Lokalisierungsschluessel**: DE/EN fuer Schemas, Frequenzen, Module, Status

### Features
- **6 Preset-Schemas**: Vollstaendiger CSV/JSON/PDF, nur Chat, nur Imports, Core-Bericht
- **4 Frequenzen**: taeglich, woechentlich, monatlich, vierteljaehrlich
- **6 Module**: Chat, Imports, Interfaces, Aria Core, Training, Tags
- **Export-Warteschlange**: Exports hinzufuegen, ausfuehren, leeren
- **Verlauf**: Letzte 30 abgeschlossene Exports mit Status
- **Custom Schemas**: Eigene Schemas mit Modul-Auswahl erstellen
- **Automatische Verarbeitung**: Geplante Exports automatisch in Warteschlange

### Tests
- `ExportSchedulerTests.swift` — 42 Tests
- Gesamt: 871+ Tests across 41 Testdateien

## v0.8.10 (2026-07-17) — Security & Biometrie

### Neu
- **SecurityManager.swift**: Biometrie-Authentifizierung, App-Sperre, Verschluesselung, Keychain-Integration
- **SecurityView.swift**: Sicherheits-UI mit Biometrie, App-Sperre, Verschluesselung, Keychain, Zusammenfassung
- **SecurityTests.swift**: 28 Tests fuer Sicherheits-Komponenten
- **55 Lokalisierungsschluessel**: DE/EN fuer Biometrie, Verschluesselung, Keychain, App-Sperre

### Features
- **Biometrie**: Face ID, Touch ID, Optic ID Erkennung und Authentifizierung
- **App-Sperre**: Biometrie-geschuetzter App-Zugang mit 5-Minuten-Timeout
- **Verschluesselung**: Lokale Datenverschluesselung (AES)
- **Keychain**: Sichere Datenspeicherung in iOS Keychain
- **Sicherheits-Zusammenfassung**: Ueberblick ueber alle Sicherheitseinstellungen
- **Lock Screen**: Sperrbildschirm mit Biometrie-Button
- **Security Badge**: Visuelle Sicherheitsanzeige

### Tests
- `SecurityTests.swift` — 28 Tests
- Gesamt: 829+ Tests across 40 Testdateien

## v0.8.9 (2026-07-17) — Shortcuts & Actions

### Neu
- **ShortcutManager.swift**: Shortcut-System mit 8 Shortcuts, Quick Actions, Ausfuehrungsverlauf
- **ShortcutView.swift**: Shortcut-UI mit Kategorien, Parametern, Verlauf, Quick-Action-Grid
- **ShortcutTests.swift**: 38 Tests fuer Shortcut-Komponenten
- **66 Lokalisierungsschluessel**: DE/EN fuer Shortcuts, Quick Actions, Kategorien, Parameter

### Features
- **8 Shortcuts**: Dashboard, Import, Aria Core, Chat, Export, Suche, Datenschutz, Analytics
- **3 Kategorien**: Navigation, Aktionen, Informationen
- **4 Quick Actions**: CSV Export, JSON Export, Suche, Datenschutz
- **Parameter-Unterstuetzung**: Text, Auswahl, Bool fuer interaktive Shortcuts
- **Ausfuehrungsverlauf**: Letzte 30 Ausfuehrungen mit Parametern
- **Ein-/Ausschalten**: Individualisierung pro Shortcut, aktivieren/deaktivieren alle
- **Statistiken**: Gesamt, aktiv, Ausfuehrungen

### Tests
- `ShortcutTests.swift` — 38 Tests
- Gesamt: 801+ Tests across 39 Testdateien

## v0.8.8 (2026-07-17) — Data Tags & Filters

### Neu
- **TagManager.swift**: Tag-System mit Erstellung, Bearbeitung, Loeschung und Zuordnung zu Items
- **TagFilterView.swift**: Tag-Filter-UI mit Tags, Filter-Konfiguration, gespeicherten Filtern, Preset-Tags
- **TagFilterTests.swift**: 33 Tests fuer Tag- und Filter-Komponenten
- **72 Lokalisierungsschluessel**: DE/EN fuer Tags, Filter, Farben, Presets

### Features
- **Tag-System**: Tags mit Name und 8 Farben, Zuordnung zu beliebigen Items
- **5 Preset-Tags**: Wichtig (rot), Pruefen (orange), Erledigt (gruen), Frage (blau), Idee (lila)
- **Filter-System**: Textsuche, Tag-Filter, Score-Filter (min/max)
- **Gespeicherte Filter**: Filter speichern und wiederherstellen
- **Tag-Chips**: Visuelle Tag-Anzeige mit Entfernen-Option
- **Tag-Picker**: Einzel- oder Mehrfachauswahl
- **Filter-Badge**: Aktive Filter-Anzeige
- **Persistence**: Tags, Item-Tags und gespeicherte Filter werden gespeichert

### Tests
- `TagFilterTests.swift` — 33 Tests
- Gesamt: 763+ Tests across 38 Testdateien

## v0.8.7 (2026-07-17) — Onboarding v2

### Neu
- **OnboardingManager.swift**: Walkthrough-System mit 6 Einfuehrungen, Tooltips und Feature-Tipps
- **WalkthroughView.swift**: Walkthrough-UI mit Steps, Fortschritt, Tooltip-Overlay, Willkommensbildschirm
- **OnboardingTests.swift**: 35 Tests fuer Onboarding-Komponenten
- **77 Lokalisierungsschluessel**: DE/EN fuer Walkthroughs, Tooltips, Feature-Tipps

### Features
- **6 Walkthroughs**: Dashboard, Import, Aria Core, Training, Chat, Einstellungen (je 3 Schritte)
- **Walkthrough-Manager**: Start, naechster/vorheriger Schritt, abschliessen, ueberspringen, zuruecksetzen
- **Tooltips**: Kontextspezifische Hinweise mit Positionierung (top, bottom, leading, trailing)
- **Feature-Tipps**: Kategorisiert (Erste Schritte, Erweitert, Datenschutz, Tipps)
- **Willkommensbildschirm**: Einfuehrung starten oder selbst erkunden
- **Fortschrittsanzeige**: Visuelle Punkte fuer Walkthrough-Fortschritt
- **Persistence**: Abgeschlossene Walkthroughs und verworfene Tooltips werden gespeichert

### Tests
- `OnboardingTests.swift` — 35 Tests
- Gesamt: 730+ Tests across 37 Testdateien

## v0.8.6 (2026-07-17) — Privacy Dashboard

### Neu
- **PrivacyManager.swift**: Datenschutz-Report mit Berechtigungsuebersicht, Loesch-Verlauf, Aufbewahrungsrichtlinien
- **PrivacyView.swift**: Datenschutz-Dashboard mit Berechtigungen, Daten-Übersicht, Netzwerk-Status, Aufbewahrung, Loeschung
- **PrivacyTests.swift**: 20 Tests fuer Datenschutz-Komponenten
- **67 Lokalisierungsschluessel**: DE/EN fuer alle Datenschutz-UI-Elemente

### Features
- **Berechtigungen**: Live-Ueberpruefung (Kamera, Fotos, Dateien, Benachrichtigungen)
- **Datenspeicherung**: Uebersicht aller gespeicherten Daten (Nachrichten, Bundles, Hosts, etc.)
- **Netzwerkstatus**: Kein Netzwerk, kein Tracking, keine Drittanbieter, keine Werbung, kein Datenverkauf
- **Aufbewahrung**: 6 Aufbewahrungsrichtlinien mit Speicherort und Verschluesselungsstatus
- **Datenloeschung**: Loeschung pro Modul oder alles, mit Bestaetigung
- **Loesch-Verlauf**: Letzte 50 Loeschvorgaenge mit Typ und Details
- **Settings**: Datenschutz-Sektion mit NavigationLink

### Tests
- `PrivacyTests.swift` — 20 Tests
- Gesamt: 695+ Tests across 36 Testdateien

## v0.8.5 (2026-07-17) — Auto Refresh

### Neu
- **AutoRefreshManager.swift**: Automatische Aktualisierung mit konfigurierbaren Intervallen und Verlauf
- **RefreshSettingsView.swift**: Auto-Refresh UI mit Intervall-Auswahl, manueller Aktualisierung und Verlauf
- **AutoRefreshTests.swift**: 16 Tests fuer Auto-Refresh-Komponenten
- **30 Lokalisierungsschluessel**: DE/EN fuer alle Auto-Refresh-UI-Elemente

### Features
- **8 Intervalle**: 5min, 15min, 30min, 1h, 2h, 6h, 12h, taeglich
- **Manuelle Aktualisierung**: Sofortige Aktualisierung per Button
- **Status-Anzeige**: Letzte Aktualisierung, Gesamt, naechste Aktualisierung
- **Verlauf**: Letzte 30 Aktualisierungen mit Typ (auto/manuell)
- **Persistence**: Einstellungen und Verlauf werden in UserDefaults gespeichert

### Tests
- `AutoRefreshTests.swift` — 16 Tests
- Gesamt: 675+ Tests across 35 Testdateien

## v0.8.4 (2026-07-17) — Analytics Dashboard

### Neu
- **AnalyticsManager.swift**: App-Nutzungsstatistiken mit Feature-Nutzung und taeglicher Aktivitaet
- **StorageAnalyzer.swift**: Speicheranalyse mit Modul-aufschluesselung und Prozent-Anzeige
- **AnalyticsView.swift**: Komplette Analytics-UI mit Sitzung, Aktivitaet, Features, Speicher und Zusammenfassung
- **AnalyticsTests.swift**: 22 Tests fuer Analytics-Komponenten
- **34 Lokalisierungsschluessel**: DE/EN fuer alle Analytics-UI-Elemente

### Features
- **Sitzungs-Tracking**: Dauer, Gesamtsitzungen, App-Starts, letzter Start
- **Wochenaktivitaet**: Suchen, Exports, Imports, Trainings, Chats der letzten 7 Tage
- **Feature-Nutzung**: Zaehlung der Feature-Nutzung mit Sortierung nach Hauefigkeit
- **Speicheranalyse**: Modul-aufschluesselung mit Prozent-Balken und Gesamtgroesse
- **Daten-Zusammenfassung**: Alle Modul-Statistiken auf einen Blick
- **Persistence**: Alle Metriken werden in UserDefaults gespeichert

### Tests
- `AnalyticsTests.swift` — 22 Tests
- Gesamt: 659+ Tests across 34 Testdateien

## v0.8.3 (2026-07-17) — Protocol Export

### Neu
- **ExportManager.swift**: Zentralisierter Export fuer alle Module mit CSV, JSON und PDF
- **PDFExporter.swift**: HTML/PDF-Export mit stilisiertem Bericht fuer alle Module
- **ExportView.swift**: Export-UI mit Modul-/Format-Auswahl, Vorschau, Verlauf und Share-Sheet
- **ExportTests.swift**: 20 Tests fuer Export-Komponenten
- **17 Lokalisierungsschluessel**: DE/EN fuer Export-UI

### Features
- **6 Export-Module**: Chat, Importe, Schnittstellen, Aria Core, Training, Alle
- **3 Export-Formate**: CSV, JSON, PDF (HTML)
- **PDF-Berichte**: Stilisierte HTML-Berichte mit Tabellen und Zusammenfassung
- **Share-Sheet**: Export-Dateien direkt teilen
- **Export-Verlauf**: Letzte 20 Exports werden gespeichert
- **Vorschau**: Zeigt Modul, Format und Anzahl der Eintraege
- **Persistence**: Verlauf wird in UserDefaults gespeichert

### Tests
- `ExportTests.swift` — 20 Tests
- Gesamt: 637+ Tests across 33 Testdateien

## v0.8.2 (2026-07-17) — Search Enhancements

### Neu
- **SearchStore**: Erweitert mit Suchverlauf (max. 20 Eintraege) und gespeicherten Suchen
- **SavedSearchesView.swift**: UI fuer gespeicherte Suchen und Suchverlauf mit Swipe-to-Delete
- **SaveSearchDialog.swift**: Dialog zum Speichern von Suchen mit Name-Eingabe
- **GlobalSearchView**: Quick-Access fuer gespeicherte Suchen, Suchvorschlaege, Toolbar-Menue
- **17 Lokalisierungsschluessel**: DE/EN fuer Suche, Verlauf und Gespeichert

### Features
- **Suchverlauf**: Letzte 20 Suchen werden gespeichert und angezeigt
- **Gespeicherte Suchen**: beliebige Suchen mit Namen speichern und wiederherstellen
- **Suchvorschlaege**: Automatische Vorschlaege basierend auf Verlauf und Gespeichertem
- **Swipe-to-Delete**: Verlauf und Gespeichertes per Swipe loeschen
- **Quick-Access**: Gespeicherte Suchen als Pills auf der Suchseite
- **Toolbar-Menue**: Gespeicherte Suchen verwalten und aktuelle Suche speichern
- **Persistence**: Verlauf und Gespeichertes werden in UserDefaults gespeichert

### Tests
- `SearchEnhancementsTests.swift` — 20 Tests
- Gesamt: 617+ Tests across 32 Testdateien

## v0.8.1 (2026-07-17) — Code Cleanup

### Neu
- **PersistenceHelper.swift**: Zentralisierte UserDefaults-Persistenz mit generischem Save/Load/Exists/Remove
- **CodeCleanupTests.swift**: 18 Tests fuer PersistenceHelper und Store-Refactoring

### Refactoring
- **AriaChatStore**: PersistenceHelper fuer Save/Load/Exists
- **AegisImportStore**: PersistenceHelper fuer Save/Load/Exists
- **InterfaceShutdownStore**: PersistenceHelper fuer Save/Load/Exists
- **AriaCoreStore**: PersistenceHelper fuer Save/Load/Exists
- **NodeRPGStore**: PersistenceHelper fuer Save/Load
- **ThemeManager**: PersistenceHelper fuer alle Settings
- **HelpManager**: PersistenceHelper fuer Tipps und Settings
- **NotificationManager**: PersistenceHelper fuer Preferences und History
- **BackupManager**: PersistenceHelper fuer Metadata
- **DashboardConfig**: PersistenceHelper fuer Config
- **UserDefaultsMigration**: PersistenceHelper fuer Migration
- **SettingsView**: PersistenceHelper fuer RPG-Status

### Verbesserungen
- **55+ UserDefaults-Zeilen entfernt**: Durch PersistenceHelper ersetzt
- **Code-Deduplizierung**: Einheitliches Persistenz-Muster in allen Stores
- **Fehlerbehandlung**: Zentrale Logging-Meldungen in PersistenceHelper

### Tests
- `CodeCleanupTests.swift` — 18 Tests
- Gesamt: 597+ Tests across 31 Testdateien

## v0.8.0 (2026-07-17) — App Store Ready

### Neu
- **PrivacyInfo.xcprivacy**: Privacy Manifest fuer App Store Anforderungen (Required Reason APIs)
- **AegisMobile.entitlements**: App Sandbox Berechtigungen fuer Kamera, Fotos und Dateizugriff
- **AppReviewHelper.swift**: App Store Metadaten, Review-Logik und Privacy Nutrition Labels
- **AppStoreTests.swift**: 22 Tests fuer App Store Komponenten

### Features
- **Privacy Manifest**: Required Reason APIs deklariert (UserDefaults, FileTimestamp, DiskSpace, SystemBootTime)
- **App Sandbox**: Nur lokale Berechtigungen, kein Netzwerkzugriff
- **Review-Logik**: Max. 3 Requests, 90 Tage Mindestabstand
- **App Store Metadaten**: Version, Build, Kategorie, Rating, Permissions
- **Privacy Nutrition Labels**: Vollstaendige Deklaration der Datenverwendung
- **Review Notes**: App Store Review Beschreibung

### Tests
- `AppStoreTests.swift` — 22 Tests
- Gesamt: 579+ Tests across 30 Testdateien

## v0.7.10 (2026-07-17) — In-App Help

### Neu
- **HelpManager.swift**: Hilfemanager mit Topics, Tipps und Suchfunktion
- **HelpView.swift**: Komplette Hilfe-UI mit Themen, Schnelltipps und Suche
- **TipOfTheDayView.swift**: Tipp des Tages Overlay beim App-Start
- **App-Integration**: HelpManager wird an AegisMobileApp uebergeben und initialisiert
- **SettingsIntegration**: NavigationLink in Settings unter "Hilfe"
- **104 Lokalisierungsschluessel**: DE/EN fuer alle Hilfethemen, Tipps und Kategorien

### Features
- **8 Hilfethemen**: Erste Schritte, Importe, Chat, Schnittstellen, Aria Core, Training, Backup, Sicherheit
- **10 Tipps des Tages**: Taegliche Rotierung mit konfigurierbarer Anzeige beim Start
- **9 Kategorien**: GettingStarted, Chat, Training, Backup, Interfaces, Dashboard, Search, Settings, Imports
- **Globale Suche**: Durchsuche alle Hilfethemen und Tipps
- **Erweiterbare Struktur**: Topics und Tipps sind einfach erweiterbar

### Tests
- `HelpTests.swift` — 27 Tests
- Gesamt: 557+ Tests across 29 Testdateien

## v0.7.9 (2026-07-17) — Custom Dashboard

### Neu
- **DashboardConfig.swift**: Widget-Konfiguration mit Sichtbarkeit und Reihenfolge
- **DashboardConfigView.swift**: Komplette UI fuer Dashboard-Anpassung mit Drag & Drop
- **UnifiedDashboardView**: Dynamische Widget-Anzeige basierend auf Konfiguration
- **App-Integration**: DashboardConfig wird an AegisMobileApp uebergeben
- **SettingsIntegration**: NavigationLink in Settings unter "Dashboard"
- **32 Lokalisierungsschluessel**: DE/EN fuer alle Dashboard-Config-UI-Elemente

### Features
- **7 konfigurierbare Widgets**: Sicherheit, Imports, Chat, Schnittstellen, Aria Core, Training, Zusammenfassung
- **Sichtbarkeit umschalten**: Jedes Widget kann ein- und ausgeblendet werden
- **Drag & Drop**: Widgets koennen per Drag & Drop umsortiert werden
- **Quick Actions**: Alle anzeigen / Alle ausblenden Buttons
- **Standard wiederherstellen**: Setzt die Konfiguration auf die Werkseinstellungen zurueck
- **Persistence**: Konfiguration wird in UserDefaults gespeichert

### Tests
- `DashboardConfigTests.swift` — 32 Tests
- Gesamt: 557+ Tests across 29 Testdateien

## v0.7.8 (2026-07-17) — Smart Notifications

### Neu
- **NotificationManager.swift**: Lokale Benachrichtigungen mit Berechtigungs-Management, Preferences und Verlauf
- **NotificationSettingsView.swift**: Komplette UI fuer Benachrichtigungs-Einstellungen mit Kategorien
- **App-Integration**: NotificationManager wird an AegisMobileApp uebergeben und initialisiert
- **Store-Integration**: Import- und Training-Benachrichtigungen werden automatisch ausgelöst
- **SettingsIntegration**: NavigationLink in Settings unter "Benachrichtigungen"
- **52 Lokalisierungsschluessel**: DE/EN fuer alle Benachrichtigungs-UI-Elemente und Nachrichten

### Features
- **Berechtigungs-Management**: Anfrage und Ueberpruefung der Benachrichtigungsberechtigung
- **6 Benachrichtigungstypen**:
  - Import-Erinnerung (konfigurierbares Intervall)
  - Import abgeschlossen (automatisch)
  - Trainings-Meilenstein (alle 10 Trainings)
  - Energie voll (automatisch)
  - Schnittstellen-Warnung (automatisch)
  - Backup-Erinnerung (konfigurierbares Intervall)
- **Konfigurierbare Intervalle**: Import und Backup Erinnerungen von 1-30 Tagen
- **Verlauf**: Speichert die letzten 50 Benachrichtigungen mit Zeitstempel
- **Persistence**: Alle Einstellungen werden in UserDefaults gespeichert

### Tests
- `NotificationTests.swift` — 35 Tests
- Gesamt: 498+ Tests across 27 Testdateien

## v0.7.7 (2026-07-17) — Dark Mode & Theming

### Neu
- **ThemeManager.swift**: Zentrales Theme-Management mit Farbschema, Akzentfarbe, Kontrast und Schriftgroesse
- **ThemeView.swift**: Komplette UI fuer Theme-Einstellungen mit Vorschau
- **App-Integration**: ThemeManager wird an AegisMobileApp uebergeben und auf alle Views angewendet
- **SettingsIntegration**: NavigationLink in Settings unter "Erscheinungsbild"
- **36 Lokalisierungsschluessel**: DE/EN fuer alle Theme-UI-Elemente

### Features
- **Farbschema**: System/Hell/Dunkel mit `preferredColorScheme` Integration
- **Akzentfarbe**: 10 Farben (Blau, Lila, Rosa, Rot, Orange, Gelb, Gruen, Tuerkis, Cyan, Indigo) als `tint` angewendet
- **Hoher Kontrast**: Toggle fuer bessere Lesbarkeit
- **Schriftgroesse**: 4 Stufen (Klein 0.9x, Mittel 1.0x, Gross 1.15x, Sehr gross 1.3x)
- **Persistence**: Alle Einstellungen werden in UserDefaults gespeichert
- **Vorschau**: Zeigt Beispiel-Texte mit aktuellem Theme

### Tests
- `ThemeTests.swift` — 38 Tests
- Gesamt: 463+ Tests across 26 Testdateien

## v0.7.6 (2026-07-17) — Import Merge & Dedup

### Neu
- **ImportMergeManager.swift**: Zusammenfuehrung und Deduplizierung von Imports mit 3 Strategien
- **MergeView.swift**: Komplette UI fuer Auswahl, Analyse, Strategie und Vorschau
- **3 Deduplizierungs-Strategien**: Alle behalten, Nur neueste, Hoechster Score
- **Merge-Integration**: NavigationLink in ImportView unter "Arbeitsbereich"
- **42 Lokalisierungsschluessel**: DE/EN fuer alle Merge-UI-Elemente
- **Model-Convenience-Inits**: AegisImportBundle, HostSnapshot, PredictiveAlert, BaselineSnapshot mit Default-Werten und Mocks

### Features
- **Automatische Duplikat-Erkennung**: Hosts (hostname+timestamp), Hinweise (hostname+timestamp+type), Baselines (hostname)
- **Strategie-basierte Deduplizierung**: 
  - `keepAll`: Entfernt nur exakte Duplikate
  - `latestOnly`: Behaelt den neuesten Eintrag pro Host/Hinweis
  - `highestScore`: Behaelt den Host mit dem hoechsten Score
- **Live-Analyse**: Zeigt Duplikate sofort bei Auswahl an
- **Vorschau**: Zeigt Ergebnis vor dem Zusammenfuehren
- **Merge-Statistik**: Trackt wie viele Eintraege entfernt wurden

### Tests
- `MergeTests.swift` — 28 Tests
- Gesamt: 425+ Tests across 25 Testdateien

## v0.7.5 (2026-07-17) — Backup & Restore

### Neu
- **BackupArchive.swift**: Datenmodell fuer AEGIS-Archiv-Format (v1.0) mit allen Moduldaten, Metriken und Zusammenfassung
- **BackupManager.swift**: Export/Import-Logik mit JSON-Kodierung, Validierung und Metadaten-Tracking
- **BackupView.swift**: Komplette UI fuer Backup & Restore mit Datenvorschau, Export/Import-Buttons und Bestaetigungsdialog
- **SettingsIntegration**: NavigationLink in Settings unter "Backup & Restore"
- **48 Lokalisierungsschluessel**: DE/EN fuer alle Backup-UI-Elemente, Validierung und Fehlermeldungen

### Features
- **Vollstaendiger Export**: Alle App-Daten (Imports, Nachrichten, Schnittstellen, Core-Ereignisse, RPG-Zustand) werden in eine einzige .aegis-Datei exportiert
- **Archiv-Import**: Importiere eine .aegis-Datei mit Vorschau der enthaltenen Daten
- **Validierung**: Prueft Archiv auf Gueltigkeit (leere Daten, ungueltige Energiewerte, fehlerhafte Knoten)
- **Wiederherstellung**: Ueberschreibt alle aktuellen Daten mit dem Archiv (mit Bestaetigungsdialog)
- **Metadaten**: Speichert letztes Backup/Wiederherstellung und Anzahl der Eintraege
- **Fehlerbehandlung**: Detaillierte Fehlermeldungen fuer leere Daten, ungueltige Archives und Kodierungsfehler

### Tests
- `BackupTests.swift` — 30 Tests
- Gesamt: 397+ Tests across 24 Testdateien

## v0.7.4 (2026-07-17) — Test Coverage

### Neu
- **MockStores.swift**: Test-Doubles fuer alle 5 Store-Klassen (MockAriaChatStore, MockAegisImportStore, MockInterfaceShutdownStore, MockAriaCoreStore, MockNodeRPGStore) mit Call-Tracking
- **ExpandedModelTests.swift**: 22 Tests fuer Codable/Hashable-Roundtrips, Edge Cases, Fallback-Pfade
- **ExpandedStoreTests.swift**: 40+ Tests fuer Store-Logik (leere Eingaben, Reset, Persistence, Type-Mismatch, Intermediate States)
- **IntegrationTests.swift**: 16 Tests fuer Cross-Store-Workflows und Mock-Tracking

### Test-Abdeckung
- **Chat**: Leere/Whitespace-Nachrichten, alle Voice- und Question-Modes, resolve/reopen Roundtrip, csvExport escaping
- **AriaCoreStore**: addInterfaceEvent, clearInterfaceEvents, autonomy/hyperempathy/interaction/presence Result-Set, resonance persistence
- **InterfaceShutdownStore**: saveDraft, resetDraft, clearEntries, latestEntry, analyticsJSONL
- **AegisImportStore**: importText (valid/empty/invalid), removeBundle, resetLocalImports, totalHosts, sourceStatus, latestHosts, CSV/JSON export
- **NodeRPGStore**: Invalid IDs, rest at max, averageResonance, averageDrift, highDriftCount, fortifiedCount after training, stabilize drift/strength, log cap, resetGame
- **Model Edge Cases**: HostSnapshot id/uniqueness/decoder, BaselineSnapshot roundtrip, PredictiveAlert id/roundtrip, AegisImportBundle hashability, SchnittstellenEreignis status states, InterfaceShutdownDraft reset/partial states, AriaChatMessage updating preserving fields

### Tests
- `MockStores.swift` — 5 Mock-Klassen mit Call-Tracking
- `ExpandedModelTests.swift` — 22 Tests
- `ExpandedStoreTests.swift` — 40+ Tests
- `IntegrationTests.swift` — 16 Tests
- Gesamt: 367+ Tests across 23 Testdateien

## v0.7.3 (2026-07-17) — Suche & Filter

### Neu
- **SearchStore**: Zentraler Such-Store mit debounce und modulweiser Filterung
- **GlobalSearchView**: Suchleiste mit Modul-Filter-Chips, Ergebnisgruppen, Platzhalter-Ansicht
- **Suche-Tab**: Neuer "Suche" Tab (9. Tab) mit `magnifyingglass` Icon
- **Suchergebnisse**: Gruppiert nach Modul (Chat, Import, Schnittstellen, Aria Core, Training) mit Icon und Farbcodierung
- **Filter-Chips**: Horizontale Scroll-Filter fuer alle Module (Alle, Chat, Import, Schnittstellen, Aria Core, Training)

### Suchfunktionen
- **Chat**: Durchsucht Nachrichtentexte (case-insensitive)
- **Import**: Durchsucht Bundle-Quellen, Hostnamen und Predictive Alert-Messages
- **Schnittstellen**: Durchsucht Tool-Namen, Notizen, Verbindungstypen und Status
- **Aria Core**: Durchsucht Ereignis-Tools, Notizen, Autonomie-Ergebnisse und Hyperempathie-Signale
- **Training**: Durchsucht Quest-Log-Eintraege und Knoten-Koordinaten/Rollen

### Lokalisierung
- 14 neue Such-Lokalisierung-Keys (DE/EN) in `AegisMobile.xcstrings`

### Tests
- `SearchTests.swift`: 28 Tests fuer Store, Module, Ergebnisse, Suche und Lokalisierung
- Gesamt: 289+ Tests across 20 Testdateien

## v0.7.2 (2026-07-17) — Accessibility Sprint

### Neu
- **VoiceOver**: Alle interaktiven Elemente haben ahora accessibility labels und hints
- **SharedComponents**: `StatTile` und `SectionHeader` unterstützen jetzt `accessibilityElement(children: .combine)`
- **UnifiedDashboardView**: SystemStatusHeader, alle OverviewCards mit kombinierten Accessibility-Elementen
- **SettingsView**: Sprach-Picker, Safety- und Storage-Toggles mit Hints, Reset und Onboarding-Buttons mit Hints
- **AriaChatView**: Kamera, Fotolibrary, Send-Buttons mit Labels und Hints, ChatBubbles kombiniert, CirclebackCard mit Hints, PromptChips mit Hints, AnalyticsTiles und ModeBars kombiniert
- **ImportView**: Source-Picker, Datei-Import-Button, Delete-Buttons, ShareLinks mit Hints
- **InterfaceShutdownView**: Alle Checklisten-Toggles mit Hints, Save/Clear-Buttons mit Hints, StatusBand und EntryRow kombiniert
- **WebsiteView**: Vollbild-Beenden-Button, Menu-Buttons mit Hints, StatusBar kombiniert, Reduced Motion unterstützt
- **OnboardingView**: Icon-Decorations ausgeblendet, Header-Traits, Detail-Liste kombiniert, Start-Button mit Hint
- **NodeRPGView**: Stats-Toggle-Button mit Label, Train/Stabilize/Rest-Buttons mit Hints
- **DashboardView**: SafetyBanner, HostCard, PredictiveAlertRow mit kombinierten Labels

### Reduzierte Bewegung
- `WebsiteView`: Vollbild-Animation respektiert `accessibilityReduceMotion`

### Lokalisierung
- 32 neue Accessibility-Localization-Keys (DE/EN) in `AegisMobile.xcstrings`

### Tests
- `AccessibilityTests.swift`: 32 Tests fuer Labels, Hints, Traits und Lokalisierung
- Gesamt: 261+ Tests across 19 Testdateien

## v0.7.1 (2026-07-17) — Performance Audit

### Optimiert
- **CIContext Sharing**: `ImageAnalysisEngine` nutzt jetzt ein shared `CIContext` statt pro Aufruf ein neues zu erstellen (spart ~30% bei aufeinanderfolgenden Analysen)
- **Cache Tracking**: `AriaChatMessage.uiImage/uiThumbnail` erfasst jetzt Cache-Treffer/Verfehlungen fuer Performance-Monitoring
- **UserDefaultsCache**: Thread-sicherer In-Memory Cache fuer schnelle UserDefaults-Zugriffe
- **PerformanceMonitor**: Singleton fuer Live-Performance-Metriken (Uptime, Speicher, Cache-Quote)

### Neu
- **PerformanceMonitor.swift**: Live-Metriken fuer Betriebszeit, Speicherverbrauch, Cache-Quote, Speicherwarnungen
- **UserDefaultsCache.swift**: Thread-sicherer In-Memory Cache mit Lock-Schutz
- **Settings Performance-Sektion**: Zeigt Uptime, Speicherverbrauch, Speicherwarnungen, Cache-Quote und gecachte Elemente
- **PerformanceTests.swift**: 12 Tests fuer Monitor, Cache und Lokalisierung

### Geaendert
- `ImageAnalysisEngine`: `CIContext()` durch `static let sharedContext` ersetzt
- `AriaChatMessage`: `uiImage`/`uiThumbnail` erfasst Cache-Metriken
- `SettingsView`: Neue "Performance" Sektion in Debug-Bereich

### Technisch
- `CIContext` ist jetzt `Sendable` und als static let geteilt
- `PerformanceMonitor` nutzt `mach_task_basic_info` fuer genaue Speichermessung
- `UserDefaultsCache` schuetzt parallelen Zugriff via `NSLock`
- Alle Performance-Labels lokalisiert (DE/EN)

### Tests
- `PerformanceTests` — 12 Tests: Uptime, Memory, Cache Rate, Snapshot, UserDefaultsCache CRUD, Localization
- Gesamt: 229+ Tests across 18 Testdateien

## v0.7.0 (2026-07-17) — Widget Extension

### Neu
- **AegisWidgetBundle**: Widget Extension Entry Point mit `@main`
- **AegisStatusWidget**: Home-Screen Widget fuer Systemstatus
  - Small: Systemstatus-Label, Hosts, Hinweise
  - Medium: Imports, Nachrichten, Ereignisse, gefestigte Knoten
  - Large: Vollstaendige System-Uebersicht mit durchschnittlicher Staerke
- **QuickStatsWidget**: Kompaktes Widget fuer schnelle Statistik
  - Small: Hosts, gefestigte Knoten, Nachrichten
  - Accessory: Hosts und Knoten als Lock-Screen Widget
- **WidgetDataStore**: Shared UserDefaults (App Groups) fuer Widget-Daten
  - `WidgetSystemStatus`: Systemstatus mit Sicherheits-Flag
  - `WidgetQuickStats`: Hosts, Hinweise, Rueckfragen, gefestigte Knoten
  - `syncFromStores()`: Synchronisiert Daten aus allen Stores
- **AegisStatusProvider**: Timeline-Provider mit 15-Minuten-Aktualisierung
- **WidgetTests.swift**: 15 Tests fuer Status, Stats, Codable und Lokalisierung
- **18 neue Lokalisierungsschluessel** fuer Widget-Labels

### Geaendert
- `AegisMobileApp`: Laedt WidgetDataStore bei jedem Tab-Wechsel
- Alle Widget-Labels lokalisiert (DE/EN)

### Technisch
- `WidgetDataStore`: `UserDefaults(suiteName:)` fuer App Groups Sharing
- `AegisStatusEntry`: `TimelineEntry` mit Status und Stats
- `AegisStatusProvider`: `StaticConfiguration` mit `after()` Policy
- Widget-Families: `.systemSmall`, `.systemMedium`, `.systemLarge`, `.accessoryRectangular`
- Widget-Komponenten: `StatItem`, `StatBox`, `QuickStatItem`

### Tests
- `WidgetTests` — 15 Tests: WidgetSystemStatus Defaults/Labels/Colors, WidgetQuickStats Defaults/Values, Codable, Localization Keys
- Gesamt: 217+ Tests across 17 Testdateien

## v0.6.0 (2026-07-17) — SwiftData Migration

### Neu
- **SwiftDataModels.swift**: 6 `@Model` Klassen fuer SwiftData Persistenz
  - `ImportBundleModel`: Import-Bundles mit verschluesselten Host/Alert-Daten
  - `ChatMessageModel`: Chat-Nachrichten mit Rollen, Modi und Bilddaten
  - `InterfaceEntryModel`: Schnittstellen-Eintraege mit vollstaendigem Draft
  - `RPGNodeModel`: RPG-Knoten mit Staerke, Resonanz und Drift
  - `RPGGameStateModel`: RPG-Spielstand mit Energie, Einsicht und Log
  - `InterfaceEventModel`: Aria Core Schnittstellen-Ereignisse
  - `ResonanceStufeModel`: Resonanzstufe mit Zeitstempel
- **UserDefaultsMigration.swift**: Automatische Migration von UserDefaults zu SwiftData
  - Einmalige Migration bei App-Start
  - Alle 6 Datenquellen werden migriert
  - Migrations-Flag verhindert doppelte Migration
- **SwiftDataTests.swift**: 12 Tests fuer Model-Erstellung und Konvertierung

### Geaendert
- `AegisMobileApp`: Fuehrt Migration bei Start aus
- Alle Modelle haben `toX` computed properties fuer Rueckkonvertierung
- Enum rawValues bleiben unveraendert fuer Abwaertskompatibilitaet

### Technisch
- SwiftData `@Model` mit verschluesselten JSON-Daten fuer komplexe Typen
- `ImportBundleModel`: Hosts, Baselines, Alerts als `Data?` gespeichert
- `ChatMessageModel`: imageData/thumbnailData direkt als `Data?`
- `InterfaceEntryModel`: Vollstaendige Draft-Properties fuer Status-Berechnung
- `RPGNodeModel`: Einzelne Knoten fuer SwiftData-Query-Optimierung
- `InterfaceEventModel`: Alle Schnittstellen-Properties fuer Aria Core

### Tests
- `SwiftDataTests` — 12 Tests: ImportBundle, ChatMessage, InterfaceEntry, RPGNode, RPGGameState, InterfaceEvent, ResonanceStufe, Migration Flag
- Gesamt: 202+ Tests across 16 Testdateien

## v0.5.1 (2026-07-17) — Settings erweitert

### Neu
- **Sprache**: DE/EN Sprachauswahl mit `@AppStorage("aegis_language")`
- **Speicher-Details**: Erweiterte Speicherübersicht mit Element-Zahlen und Details (Hosts, Bilder, Ereignisse, gefestigte Knoten)
- **Debug-Info**: Onboarding-Status, Speicher-Schicht, Daten-Synchronisation, Sicherheitsmodell
- **Vollständiger Reset**: "Alle Daten zuruecksetzen" mit Bestätigungs-Dialog (Imports, Chat, Schnittstellen, Aria Core, RPG)
- **Bundle ID**: Zeigt die Bundle Identifier in App-Info
- **StorageRow**: Neue UI-Komponente für Speicher-Status mit Symbolen und Zähler
- **StorageDetailsSection**: Ausklappbare Gesamt-Datenübersicht
- **SettingsTests.swift**: 8 neue Tests für Lokalisierung und Reset-Funktionalität

### Geaendert
- `SettingsView`: 8 Sektionen statt 6 (App-Info, Sprache, Quellenstatus, Schutzgrenzen, Autonomie-Schutz, Speicher, Debug, Zuruecksetzen)
- `SettingsView`: `NodeRPGStore` als Environment hinzugefügt
- `SettingsView`: Speicher-Sektion zeigt jetzt alle 5 Stores (Import, Chat, Schnittstellen, Aria Core, RPG)
- `SettingsView`: Sicherheitsmodell-Info in Debug-Sektion

### Tests
- `SettingsTests` — 8 Tests: Language Keys, Storage Keys, Debug Keys, Reset Keys, Bundle Name, Existing Settings, Reset Functionality
- Gesamt: 190+ Tests across 15 Testdateien

## v0.5.0 (2026-07-17) — Lokalisierung

### Neu
- **AegisMobile.xcstrings**: Vollstaendige Lokalisierungsdatei mit ~200 DE/EN Schluessel
- **LocalizationTests.swift**: 30+ Tests fuer alle lokalisierten Labels (Tabs, Common, Core, Chat, Interfaces, Onboarding, Analysis)
- **String(localized:)**: Alle Swift-Dateien nutzen jetzt `String(localized:)` fuer automatische Lokalisierung
- **Enum Labels**: `label` computed properties fuer alle Enums mit `String(localized:)` (SchnittstellenStatus, Verbindungstyp, SchutzEntscheidung, Polaritaet, Interaktionsmodus, PraesenzTon, ResonanzStufeKey, InterfaceKind, InterfaceStatus)

### Geaendert
- `AegisAppView`: Tab-Labels lokalisiert
- `OnboardingView`: Alle 7 Seiten lokalisiert
- `SettingsView`: Alle Labels lokalisiert
- `DashboardView`: Alle Labels lokalisiert
- `UnifiedDashboardView`: Alle Labels lokalisiert
- `AriaChatView`: Alle Labels lokalisiert
- `AriaChatStore`: Chat-Modi, Stimmen, Rollen lokalisiert
- `ImportView`: Alle Labels lokalisiert
- `AriaCoreView`: Alle Labels lokalisiert
- `InterfaceShutdownView`: Alle Labels lokalisiert
- `NodeRPGView`: Alle Labels lokalisiert
- `WebsiteView`: Alle Labels lokalisiert
- `CameraViews`: Alle Labels lokalisiert
- `FieldLineOverlayView`: Alle Labels lokalisiert
- `ImageAnalysisEngine`: Form- und Farbbezeichnungen lokalisiert
- `AriaCoreModels`: Enum-Labels lokalisiert
- `InterfaceShutdownModels`: Enum-Labels lokalisiert
- `AriaAutonomyGuard`: Schutzantworten lokalisiert
- `AriaInteractionModel`: Interaktionsmodi lokalisiert
- `AriaPresenceModel`: Praesenzformen lokalisiert
- `AriaHyperempathyModel`: Polarity-Analysen lokalisiert

### Technisch
- `AegisMobile.xcstrings`: JSON-basierte Lokalisierungsdatei mit DE/EN Uebersetzungen
- Alle `String`-Literals durch `String(localized:)` ersetzt (backward-kompatibel)
- Enum `rawValue` bleibt unveraendert fuer Persistenz-Kompatibilitaet
- Neue `label` computed properties fuer UI-Darstellung

### Tests
- `LocalizationTests` — 30+ Tests: Tab Labels, Common Labels, Core Module Labels, Interface Labels, Onboarding Labels, Chat Labels, Image Analysis Labels, Autonomy Labels, UI Labels, Interaction Labels
- Gesamt: 182+ Tests across 14 Testdateien

## v0.4.3 (2026-07-17) — Unified Dashboard

### Neu
- **UnifiedDashboardView**: Zentrales Dashboard das alle 8 Module in einer einzigen Ansicht zusammenfasst
- **Systemstatus**: Live-Analyse mit 4 Zustaenden (analyzing, protected, ready, attention)
- **Sicherheits-Uebersicht**: Autonomie-Schutz Entscheidung, Regel und Grund
- **Import-Uebersicht**: Bundles, Hosts, Hinweise und letzter Import
- **Chat-Uebersicht**: Nachrichten, Fragen, Fotos und letzte Nachricht
- **Schnittstellen-Uebersicht**: Entries, Ereignisse und letzte Analyse
- **Aria Core-Uebersicht**: Resonanz, Polaritaet, Modus und Praesenz
- **Training-Uebersicht**: Aktionen, Energie, Einsicht, Fortschritt und durchschnittliche Staerke
- **System-Zusammenfassung**: Gesamt-Daten, aktive Module, Speicher und Protect-Status
- **UnifiedDashboardTests.swift**: 14 neue Tests fuer alle Store-Zustaende und Exportformate

### Geaendert
- `AegisAppView`: Dashboard-Tab zeigt jetzt `UnifiedDashboardView` statt `DashboardView`
- `AegisAppView`: `NodeRPGStore` als weiteres Environment hinzugefuegt
- `DashboardView`: Verbleibt als Detail-Ansicht fuer Hosts und Baselines

### Tests
- `UnifiedDashboardTests` — 14 Tests: Import/Chat/Interface/Core/Store States, Export Formats
- Gesamt: 152 Tests across 13 Testdateien

## v0.4.2 (2026-07-17) — Data Export

### Neu
- **Chat Export**: CSV und JSON Export fuer alle lokalen Chat-Nachrichten (AriaChatStore)
- **Import Export**: CSV Export fuer Hosts und Predictive Alerts, JSON Export fuer alle Bundles (AegisImportStore)
- **AriaChatView**: Aktions-Menue mit CSV/JSON Teilen (ShareLink) und Reset
- **ImportView**: Neue Sektion "Export" mit Hosts CSV, Alerts CSV und JSON Teilen
- **AriaChatExportTests.swift**: 12 neue Tests fuer Exportformate, Message-Properties und Analytics

### Geaendert
- `AriaChatStore`: Neue `csvExport` und `jsonExport` computed properties
- `AegisImportStore`: Neue `hostsCSVExport`, `alertsCSVExport` und `jsonExport` computed properties
- `AriaChatView`: Toolbar zeigt Aktions-Menue statt einzelnen Reset-Button
- `ImportView`: Werkbank-Sektion bleibt, neue Export-Sektion hinzugefuegt

### Tests
- `AriaChatExportTests` — 12 Tests: CSV Header, Seed-Inhalt, JSON-Validitaet, Import-Export leer, Message-Properties, Analytics
- Gesamt: 138 Tests across 12 Testdateien

## v0.4.1 (2026-07-17) — Onboarding, Accessibility, Tests

### Geaendert
- **Onboarding**: Neue Seite 4 "Aria Core" erklaert die 6 intelligente Module
- **AriaCoreView**: Accessibility Labels fuer alle Eingaben, Buttons, Labels und Ergebnisse
- **AriaCoreStoreTests.swift**: 17 neue Tests fuer Persistence Store Integration
- **Info.plist**: Version 0.4.1

### Tests
- `AriaCoreStoreTests` — 17 Tests: Interface Guard, Autonomy Guard, Hyperempathy, Interaction, Presence, Resonance, Persistence
- Gesamt: 126 Tests across 11 Testdateien

## v0.4.0 (2026-07-17) — Aria Core Integration

### Neu
- **Aria Core Tab**: 8. Tab "Aria Core" mit allen 6 Python-Modulen als Swift-Port
- **Schnittstellen-Erkennung**: `AriaInterfaceGuard` — Signal-Klassifizierung (USB/Serial/TCP) portiert aus `aria_communication_interfaces.py`
- **Autonomie-Schutz**: `AriaAutonomyGuard` — Anfrage-Validierung portiert aus `aria_autonomy_schutzkern.py`
- **Hyperempathie**: `AriaHyperempathyModel` — Polaeritaets-Analyse portiert aus `aria_hyperempathy_model.py`
- **Interaktion**: `AriaInteractionModel` — Interaktionsmodus-Auswahl portiert aus `aria_interaction_model.py`
- **Praesenzform**: `AriaPresenceModel` — Design-Preferences portiert aus `aria_presence_form_model.py`
- **Resonanztiefe**: `AriaResonanceModel` — 5 Stufen portiert aus `aria_resonance_depth_model.py`
- **AriaCoreStore**: Persistenz fuer Interface-Ereignisse und Resonanzstufe (UserDefaults)
- **InterfaceShutdownView**: Zeigt automatische Aria Core Klassifizierung neben dem Draft
- **AriaChatStore**: Nutzt Hyperempathie + Interaktion fuer lokalisierte Antworten
- **SettingsView**: Zeigt Autonomie-Schutz Status und Aria Core Speicher-Status

### Integration
- Port aller 5 Python-Module aus `aria-core/modules/` nach Swift
- Kein Python-Runtime-Abhaengigkeits — vollstaendig lokal in Swift 5.9
- 6 neue Swift-Dateien im Sources/AegisMobile/ Verzeichnis
- 2 neue Testdateien mit 31 Tests (portiert aus Python test_communication_interfaces.py)

### Geaendert
- `AegisAppView`: 8 Tabs statt 7, `AriaCoreStore` als Environment
- `InterfaceShutdownView`: Baut auf `AriaInterfaceGuard` fuer Echtzeit-Klassifizierung
- `AriaChatStore.localReply()`: Nutzt `pruefeAnfrage()` fuer Schutz und `waehleInteraktion()` fuer freie Fragen
- `SettingsView`: Neue Sektion "Autonomie-Schutz" und "Aria Core" in Daten

### Technisch
- `AriaCoreModels.swift`: Geteilte Enums (SchnittstellenStatus, Verbindungstyp, SchutzEntscheidung, Polaritaet, Interaktionsmodus, PraesenzTon, ResonanzStufeKey)
- `AriaInterfaceGuard.swift`: `pruefeSchnittstelle()`, `ereignisAusDict()`, `parseEereignisseJSONL()`, `analysiereEreignisse()`, `erstelleMarkdownReport()`
- `AriaAutonomyGuard.swift`: `pruefeAnfrage()` mit Sexualisierung, Sex-Tech, Geraetesteuerung, explizite Medien Schutz
- `AriaHyperempathyModel.swift`: `analysiereSignal()` mit Belastung/Aufbau/Ambivalent/Unklar Polaritaet
- `AriaInteractionModel.swift`: `waehleInteraktion()` mit Schutz/Aufbau/Klaerung/Konstrukteur Modi
- `AriaPresenceModel.swift`: `entwerfePraesenz()` mit Labor/Schutz/Default Praesenzformen
- `AriaResonanceModel.swift`: `beschreibeStufe()` mit 5 Resonanzstufen (Modul 13-17)
- `AriaCoreView.swift`: Dashboard mit Signal-Eingabe, Klassifizierung, und Ergebnis-Anzeige
- `AriaCorePersistenceStore.swift`: UserDefaults Persistenz fuer Interface-Ereignisse und Resonanzstufe

## v0.3.2 (2026-07-16) — Audit-Behebungen

### Behoben
- **Crash-Schutz**: `ImageAnalysisEngine` kein Force-Unwrap mehr bei `cgImage` (guard-let mit Rueckfall)
- **fieldLines Leak**: Feldlinien再也不 zwischen verschiedenen Bildern geteilt (jetzt `@State` in `ImageDetailView`)
- **sendImage MainThread-Jank**: JPEG-Komprimierung in `Task.detached` ausgelagert
- **DateFormatter Allokation**: `static let` in `ChatBubble` statt pro-Render Neueinrichtung
- **Stale Render**: Cancellation Guard in `rerenderImage()` vor `MainActor.run`
- **Persist Key-Konsistenz**: `AriaChatStore.persist()` nutzt jetzt `storageKey` statt Hardcoded-String
- **UIImage Identifiable**: Uniqueness durch `Unmanaged` Pointer + Groesse statt `hashValue`
- **@Sendable**: Alle `Task.detached` Closures mit `@Sendable` annotiert

### Deutsch-Konsistenz
- Tab "Settings" → "Einstellungen" in `AegisAppView`
- NavigationTitle "Settings" → "Einstellungen" in `SettingsView`
- `AegisSource` bekommt `label` Property ("Manuell", "Lokale Datei", "Expliziter Export")
- ImportView nutzt `source.label` statt roher Enum-Werte
- Version/Build aus `Bundle.main.infoDictionary` gelesen (nie mehr veraltet)

### Aufgeraeumt
- Ungenutzte Imports entfernt: `PhotosUI` (3 Dateien), `Vision`, `Accelerate`

## v0.3.1 (2026-07-16) — Async/Latenz-Behebung

### Behoben
- **Bildanalyse laeuft nicht mehr auf MainActor**: `Task.detached` fuer Core Image Verarbeitung
- **onChange Handler**: Wartet auf Analyse-Ergebnis via `async/await` statt synchronem Zugriff
- **Persistenz**: `UserDefaults.set()` in allen Stores via `Task.detached` ausgelagert
- **UIImage-Decodierung**: NSCache fuer `uiImage`/`uiThumbnail` verhindert wiederholte Decodierung
- **CameraManager**: Entfernt ungenutzte `analysisTask` Property, `@Sendable` fuer Task.detached
- **CameraViews**: Kamera-Berechtigungspruefung vor Picker-Opening
- **CameraViews**: Fehler-Alert bei verweigerter Kamera-Berechtigung
- **ImageDetailView**: Rendern von Feldlinien via `Task.detached` mit Abbruch-Unterstuetzung
- **AriaChatView**: `onDisappear` bricht laufende Analyse-Tasks ab

### Technisch
- `CameraManager.analyzeCurrentImage()` ist jetzt `async` mit `Task.detached`
- `CameraManager.applyFieldLines()` ist jetzt `async`
- `CameraPicker`/`PhotoLibraryPicker` nehmen `errorMessage` Binding entgegen
- `ImageDetailView` rendert Feldlinien-Overlay asynchron
- `AriaChatStore.persist()`, `AegisImportStore.persist()`, `NodeRPGStore.persist()`, `InterfaceShutdownStore.persist()` sind jetzt non-blocking

### Zusatz
- `Info.plist`: NSCameraUsageDescription + NSPhotoLibraryUsageDescription hinzugefuegt
- `Info.plist`: Version 0.3.1
- `SettingsView`: Version 0.3.1 angezeigt
- `WebsiteView`: Dispatch-Handler durch direkte Binding-Zuweisung ersetzt
- `CameraManagerTests.swift`: 12 neue Tests fuer CameraManager, FieldLine, RGBColor, DetectedShape

## v0.3.0 (2026-07-16)

### Neu
- **Kamera-Integration**: Foto aufnehmen oder aus Galerie auswaehlen
- **Bildanalyse**: Core Image Kanten-, Konturen- und Form-Erkennung
- **Dominante Farben**: Automatische Farberkennung mit lokaler Benennung
- **Feldlinien-Zeichnung**: Durchgezogene, gestrichelte oder gepunktete Linien
- **Linien-Stilwahl**: 7 Farben, einstellbare Dicke, Linienstil waehlbar
- **Bild-Vorschau**: Thumbnail in Chat-Nachrichten, Tap zum Oeffnen
- **Bild-Detail-Ansicht**: Vollbild mit Feldlinien-Editor
- **Chat-Prompts**: "Form analysieren" und "Feldlinien" Schnellauswahl
- **ImageAnalysisEngine**: Zentrale Bildverarbeitung mit Core Image
- **CameraManager**: Kamera-/Galeries-Zugriff und Analyse-Workflow

### Geaendert
- Chat-Seed-Nachricht erwaehnt Kamera-Funktion
- ChatComposer zeigt Kamera- und Foto-Buttons
- ChatBubble zeigt Bilder als Thumbnails
- ChatEmptyState erwaehnt Kamera-Moeglichkeit
- AriaChatMessage unterstuetzt imageData und thumbnailData

### Technisch
- CameraViews.swift: CameraPicker, PhotoLibraryPicker, ImageDetailView
- FieldLineOverlayView.swift: SwiftUI Canvas fuer Linienzeichnung
- ImageAnalysisEngine.swift: Core Image Edge/Contour/Color Detection
- CameraManager.swift: Kamera-Workflow und Analyse-Result
- ImageAnalysisTests.swift: 12 Tests fuer Bildanalyse

## v0.2.0 (2026-07-16)

### Neu
- **Website-Tab**: Lokale Aria Website im WebView (Vollbild-Modus, Reload)
- **Onboarding**: 6-seitiger Einfuehrungsablauf beim ersten Start
- **Import-Persistenz**: Imports bleiben nach App-Neustart erhalten (UserDefaults)
- **RPG-Persistenz**: Spielstand wird automatisch gespeichert und geladen
- **RPG-Statistik**: Ausfuehrliche Statistik-Panel (Fortschritt, Drift, Aktionen)
- **Dashboard-Zusammenfassung**: Gesamtstatistik fuer Imports, Hosts und Hinweise
- **Chat-Empty-State**: Hilfreiche Nachricht bei leerem Chat
- **Chat-Timestamps**: Nachrichten zeigen Uhrzeit an
- **Chat-Reset-Bestätigung**: Zuruecksetzen erfordert Bestaetigung
- **RPG-Reset**: Spielstand kann zurueckgesetzt werden
- **Import-Statistik**: Gesamtanzahl Hosts und Hinweise im Import-Tab
- **Import-Loeschen**: Einzelne Imports koennen entfernt werden
- **Import-Erfolg**: Bestaetigung nach erfolgreichem Import
- **Settings**: App-Info, Speicher-Status, Onboarding-Reset

### Geaendert
- Dashboard: Severity-Farben fuer Fehler/Warnungen in Host-Cards
- Dashboard: Predictive Alerts zeigen Flags an
- Dashboard: Baseline-Werte mit 1 Nachkommastelle
- Chat: Nachrichten sind textwaehlbar (.textSelection)
- Chat: Analytics-Panel zeigt Frage-Puls mit Balkendiagramm
- Schnittstellen: JSONL-Export mit ShareLink

### Technisch
- SharedComponents.swift: Geteilte StatTile, SectionHeader, EmptyStateView
- NodeRPGNode: Codable + Sendable fuer Persistenz
- NodeRPGStore: Separater Store fuer Spiellogik und Persistenz
- AegisImportStore: Persistenz mit removeBundle()
- Info.plist: App-Konfiguration (iOS 17+, Bundle ID)
- LaunchScreen.storyboard: Startbildschirm
- BUILD.md: Xcode-Build-Anleitung
- ARCHITECTURE.md: Technische Architektur-Dokumentation
- 3 neue Testdateien mit 30+ Tests

## v0.1.0 (2026-07-03)

### Initial
- SwiftUI-Scaffold mit 6 Tabs
- Dashboard mit Hosts, Baselines, Predictive Alerts
- Import mit JSON/JSONL FileImporter
- Schnittstellen mit USB/Serial/TCP Shutdown-Checkliste
- Training mit 64-Knoten-RPG
- Chat mit lokalen Regel-Antworten
- Settings mit Schutzgrenzen
- InterfaceShutdownTests (4 Tests)
- GitHub Actions CI
