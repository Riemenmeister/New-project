# Linear Issue: AEGIS iOS - Passive Kommunikationsschnittstellen-Checkliste

Status: Bereit zur Anlage in Linear

## Titel

AEGIS iOS: Passive Kommunikationsschnittstellen-Checkliste

## Beschreibung

Eine passive SwiftUI-Ansicht fuer USB-/Serial-/TCP-Failsafe-Status bereitstellen. Die App darf keine echten Ports scannen, keine Verbindung steuern und keinen Sync automatisch bestaetigen.

## Scope

- Lokales Formular fuer Verbindungstyp, Toolname und Shutdown-Checkliste.
- Abgeleiteter Status gemaess Failsafe-Regeln.
- Persistentes lokales Speichern von Protokolleintraegen via App-Speicher.
- Anschluss an lokalen JSONL-Analytics-Contract fuer spaeteren Export.
- JSONL-Exporttext und ShareLink fuer gespeicherte lokale Protokolle.
- Lokaler Markdown-Report aus JSONL fuer Data-Analytics-Abnahme.
- Lokaler CSV-Export aus JSONL fuer Tabellen-/Board-Auswertung.
- Sichtbare Warnung bei unklarem Zustand.
- Tab-Einbindung als `Schnittstellen`.
- README/Architekturdiagramm um Schutzgrenzen erweitern.

## Nicht Im Scope

- Kein Portscan.
- Kein USB-/Serial-/TCP-Zugriff.
- Kein Hintergrundpolling.
- Kein Push/Remote-Sync.
- Kein automatisches `MANUAL SYNC CONFIRMED`.
- Kein Zugriff auf PC, OBS, NAS, Cloud oder externe Tools.

## Akzeptanzkriterien

- Ohne manuelle Pflichtbestaetigungen bleibt Status `SYNC PENDING - MANUAL VERIFICATION REQUIRED`.
- Nach Software-Trennung, aber ohne Port-/OS-Freigabe zeigt die App `SOFTWARE DISCONNECTED`.
- Nach Port- und OS-Freigabe, aber ohne physische Trennung zeigt die App `PORT RELEASED`.
- Nach physischer Trennung, aber ohne Daten-/Tooling-Bestaetigung zeigt die App `PHYSICAL DISCONNECTED`.
- Bei unklarem Fehlerstatus zeigt die App `FAULT - HOLD CONNECTION`.
- `MANUAL SYNC CONFIRMED` erscheint nur, wenn alle Pflichtfelder manuell gesetzt sind.
- Protokolleintraege bleiben lokal und werden nicht remote synchronisiert.
- Ein spaeterer JSONL-Export nutzt nur manuell gespeicherte lokale Protokolleintraege.
- JSONL-Export nutzt die Contract-Feldnamen und keine internen Swift-Property-Namen.
- JSONL-Beispieldatei kann per CLI in einen Markdown-Report mit Status- und Verbindungstypverteilung umgewandelt werden.
- JSONL-Beispieldatei kann per CLI in CSV fuer Data-Analytics umgewandelt werden.
- Settings und README nennen die USB-/Serial-/TCP-Schutzgrenze.

## Aktueller Implementierungsstand

- `Sources/AegisMobile/InterfaceShutdownModels.swift` angelegt.
- `Sources/AegisMobile/InterfaceShutdownStore.swift` angelegt.
- `Sources/AegisMobile/InterfaceShutdownView.swift` angelegt.
- `AegisAppView.swift` um Tab `Schnittstellen` erweitert.
- `SettingsView.swift` um Schutzregel gegen USB-/Serial-/TCP-Scans erweitert.
- `README.md` und Architekturdiagramm aktualisiert.
- `ARIA_Kommunikationsschnittstellen_Analytics_Contract_2026-07-03.md` als lokaler Datenvertrag erstellt.
- JSONL-Export in `InterfaceShutdownStore` und `InterfaceShutdownView` implementiert.
- `aria-core/aria_interface_report.py` fuer lokale Markdown-Reports angelegt.
- Beispielreport `outputs/ARIA_Kommunikationsschnittstellen_Report_2026-07-03.md` erzeugt.
- CSV-Beispielreport `outputs/ARIA_Kommunikationsschnittstellen_Report_2026-07-03.csv` erzeugt.
- Linear-importfreundliche JSON-Datei `Linear_Issue_AEGIS_iOS_Kommunikationsschnittstellen_2026-07-03.json` erstellt.
- Swift Package Test-Target `AegisMobileTests` angelegt.
- `InterfaceShutdownTests.swift` prueft Statusfolge, Fault-Override und JSONL-CodingKeys.
- GitHub Actions Workflow `aegis-mobile-ios-tests.yml` fuer macOS `swift test` angelegt.

## Verifikation

- Python-Kernmodul `aria-core/modules/aria_communication_interfaces.py` hat 9 lokale Tests bestanden.
- Swift/iOS-Build ist auf dem aktuellen Windows-System nicht ausgefuehrt, weil `swift`/Xcode nicht verfuegbar ist.
- Mac-Abnahme: `cd aria-mobile-ios && swift test`.
- CI-Abnahme: GitHub Actions `AEGIS Mobile iOS Tests`.

## Labels

- iOS
- product-design
- safety
- local-only
- communications
