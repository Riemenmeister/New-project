# Kommunikationsschnittstellen iOS Product Plan

Status: Erste SwiftUI-Umsetzung vorhanden; keine Live-Schnittstelle

Ziel: Die USB-/Serial-/TCP-Failsafe-Logik aus `aria-core/modules/aria_communication_interfaces.py` als passive mobile Status- und Checklistenansicht nutzbar machen, ohne Portscan, Hintergrundpolling, Geraetesteuerung oder automatische Synchronisierung.

## Produktentscheidung

Die iOS-App darf keine echte USB-, Serial- oder TCP-Verbindung kontrollieren. Sie zeigt nur manuell importierte oder manuell eingegebene Statusinformationen an und hilft dem Nutzer, die sichere Trennung zu dokumentieren.

## Zielnutzer-Flow

1. Nutzer oeffnet den Bereich `Schnittstellen`.
2. Nutzer waehlt Verbindungstyp:
   - USB
   - Serial/COM
   - TCP/Socket
   - Laufwerk/Export
   - Unklar
3. Nutzer setzt manuelle Statusfelder:
   - Software getrennt
   - Port freigegeben
   - OS-Zugriff frei
   - Physisch getrennt
   - Lokale Daten lesbar
   - Server/Tooling fehlerfrei
4. App zeigt einen abgeleiteten Status:
   - `SYNC PENDING - MANUAL VERIFICATION REQUIRED`
   - `SOFTWARE DISCONNECTED`
   - `PORT RELEASED`
   - `PHYSICAL DISCONNECTED`
   - `MANUAL SYNC CONFIRMED`
   - `FAULT - HOLD CONNECTION`
5. Nutzer kann einen lokalen Protokolleintrag speichern.
6. Nutzer kann gespeicherte Eintraege als lokalen JSONL-Text anzeigen und teilen.

## UX-Regeln

- Keine Erfolgsmeldung, solange `Physisch getrennt`, `Lokale Daten lesbar` und `Server/Tooling fehlerfrei` nicht manuell gesetzt sind.
- Warnzustand `FAULT - HOLD CONNECTION` sichtbar anzeigen, wenn ein Pflichtfeld unklar bleibt.
- Primaere Aktion bleibt `Protokoll speichern`, nicht `Verbinden`, `Scannen` oder `Sync`.
- JSONL-Export wird nur aus gespeicherten lokalen Eintraegen erzeugt.
- Statuschips duerfen kompakt sein; die Ansicht soll wie ein Werkzeug wirken, nicht wie eine Landingpage.
- Keine Push-Benachrichtigungen und kein Hintergrundtimer.

## SwiftUI-Schnittmodell

Umgesetzte lokale Typen:

```swift
enum InterfaceKind: String, CaseIterable, Identifiable {
    case usb = "USB"
    case serial = "Serial/COM"
    case tcp = "TCP/Socket"
    case drive = "Laufwerk/Export"
    case unknown = "Unklar"

    var id: String { rawValue }
}

enum InterfaceStatus: String {
    case pending = "SYNC PENDING - MANUAL VERIFICATION REQUIRED"
    case softwareDisconnected = "SOFTWARE DISCONNECTED"
    case portReleased = "PORT RELEASED"
    case physicalDisconnected = "PHYSICAL DISCONNECTED"
    case manualConfirmed = "MANUAL SYNC CONFIRMED"
    case fault = "FAULT - HOLD CONNECTION"
}

struct InterfaceShutdownEntry: Identifiable, Codable, Hashable {
    var id: UUID
    var createdAt: Date
    var kind: InterfaceKind
    var toolName: String
    var softwareDisconnected: Bool
    var portReleased: Bool
    var osAccessClear: Bool
    var physicallyDisconnected: Bool
    var localDataReadable: Bool
    var toolingHealthy: Bool
    var unclearOrFault: Bool
    var status: InterfaceStatus
    var notes: String
}
```

## Ableitungslogik

- Wenn ein Fehler-/Unklar-Feld aktiv ist: `FAULT - HOLD CONNECTION`.
- Wenn keine physische Trennung bestaetigt ist: `SYNC PENDING - MANUAL VERIFICATION REQUIRED`.
- Wenn physisch getrennt, aber lokale Daten oder Tooling nicht bestaetigt sind: `PHYSICAL DISCONNECTED`.
- Wenn alle Pflichtfelder bestaetigt sind: `MANUAL SYNC CONFIRMED`.

## Analytics-Anschluss

Der lokale Datenvertrag liegt in:

```text
ARIA_Kommunikationsschnittstellen_Analytics_Contract_2026-07-03.md
```

Die iOS-Felder entsprechen den JSONL-Feldern:

- `softwareDisconnected` -> `software_getrennt`
- `portReleased` -> `port_freigegeben`
- `osAccessClear` -> `os_zugriff_frei`
- `physicallyDisconnected` -> `physisch_getrennt`
- `localDataReadable` -> `lokale_daten_lesbar`
- `toolingHealthy` -> `tooling_fehlfrei`
- `unclearOrFault` -> `fehler_oder_unklar`

Der Export schreibt nur lokale, manuell gespeicherte Protokolleintraege als JSONL-Text. Kein Live-Sync.

Fuer Data-Analytics-Abnahme kann die JSONL-Datei lokal in einen Markdown-Report umgewandelt werden:
CSV-Ausgabe fuer Tabellen-/Board-Auswertung ist ebenfalls verfuegbar.

```text
aria-core/aria_interface_report.py
```

Beispielreport:

```text
outputs/ARIA_Kommunikationsschnittstellen_Report_2026-07-03.md
outputs/ARIA_Kommunikationsschnittstellen_Report_2026-07-03.csv
```

## Linear-Issue-Entwurf

Titel:

`AEGIS iOS: Passive Kommunikationsschnittstellen-Checkliste`

Beschreibung:

```markdown
## Ziel
Eine passive SwiftUI-Ansicht fuer USB-/Serial-/TCP-Failsafe-Status bauen. Die App darf keine echten Ports scannen, keine Verbindung steuern und keinen Sync automatisch bestaetigen.

## Scope
- Lokales Formular fuer Verbindungstyp, Toolname und Shutdown-Checkliste.
- Abgeleiteter Status gemaess Failsafe-Regeln.
- Lokales Speichern eines Protokolleintrags.
- Lokaler JSONL-Export gemaess Analytics Contract.
- Sichtbare Warnung bei unklarem Zustand.

## Nicht im Scope
- Kein Portscan.
- Kein USB-/Serial-/TCP-Zugriff.
- Kein Hintergrundpolling.
- Kein Push/Remote-Sync.
- Kein automatisches `MANUAL SYNC CONFIRMED`.

## Akzeptanzkriterien
- Ohne manuelle Pflichtbestaetigungen bleibt Status `SYNC PENDING - MANUAL VERIFICATION REQUIRED`.
- Bei unklarem Fehlerstatus zeigt die App `FAULT - HOLD CONNECTION`.
- `MANUAL SYNC CONFIRMED` erscheint nur, wenn alle Pflichtfelder manuell gesetzt sind.
- Protokolleintraege bleiben lokal.
- JSONL-Export nutzt nur manuell gespeicherte lokale Eintraege.
- JSONL-Export verwendet die Contract-Feldnamen `software_getrennt`, `port_freigegeben`, `os_zugriff_frei`, `physisch_getrennt`, `lokale_daten_lesbar`, `tooling_fehlfrei` und `fehler_oder_unklar`.
- README/Docs nennen die Schutzgrenzen.
```

## Implementierungsschritte

1. Erledigt: `InterfaceShutdownEntry`, `InterfaceStatus` und `InterfaceShutdownDraft` in eigener Datei ergaenzt.
2. Erledigt: Lokalen `InterfaceShutdownStore` analog zum Chat-/Import-Store angelegt.
3. Erledigt: SwiftUI-Ansicht mit Verbindungstyp-Picker, Toggle-Checkliste, Statusband und Notizfeld gebaut.
4. Erledigt: Ansicht als eigener Tab `Schnittstellen` eingehaengt.
5. Erledigt: README und Architekturdiagramm um den passiven Schnittstellenstatus erweitert.
6. Erledigt: Analytics Contract fuer JSONL-Protokolle erstellt.
7. Erledigt: JSONL-Exporttext und ShareLink in der iOS-Ansicht ergaenzt.
8. Erledigt: Lokalen Markdown-Report fuer JSONL-Beispieldaten erzeugt.
9. Erledigt: Swift Package Test-Target `AegisMobileTests` fuer Statusfolge und JSONL-CodingKeys ergaenzt.
10. Erledigt: macOS GitHub-Actions-Gate fuer `swift test` angelegt.
11. Erledigt: CSV-Export und Linear-JSON-Artefakt fuer Data-Analytics/Linear ergaenzt.
12. Offen: Auf macOS/Xcode bauen und UI pruefen; auf Windows nur statische Dateipruefung moeglich.
