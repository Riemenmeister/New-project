# AEGIS Mobile iOS v0.8.28

Status: SwiftUI-Scaffold fuer eine passive mobile AEGIS-Schnittstelle.

Dieses Paket ist ein Xcode-Startpunkt fuer eine native iOS-App. Es liest nur manuell importierte lokale AEGIS-Exportdaten und zeigt sie in getrennten lokalen Tabs an, darunter:

- Dashboard
- Import
- Visualisierung
- Training
- Chat
- Settings

## Visualisierung

Der Visualisierungs-Tab nutzt Swift Charts fuer lokale Diagramme. Datenquellen bekommen eine sichtbare Herkunftsnotiz, die Datendichte wird als Caption angezeigt, und duenn belegte Charttypen wechseln auf eine ehrlichere Fallback-Darstellung. Vergleichs- und Kompositionscharts werden fuer die Anzeige nach Wert sortiert; Trend-, Flaechen- und Scatter-Achsen behalten ihre vorhandene Reihenfolge. Kreisdiagramme zeigen hoechstens fuenf positive Hauptsegmente und buendeln weitere positive Segmente als `Andere`. Wenn Kreisdiagrammdaten gebuendelt oder nicht-positive Segmente ausgeblendet werden, zeigt die App direkt unter dem Chart eine Praesentationsnotiz mit Anzahl, Wert und Anteil an der positiven Summe. Unter jedem Chart steht ausserdem eine kompakte Werte-Zusammenfassung mit Summe, Minimum und Maximum; Uebersichts-Charts geben diese Hinweise auch in der kombinierten Accessibility-Zusammenfassung weiter.

Scatterplots gelten erst ab 12 plottbaren Punkten mit numerischer oder zeitlicher X-Achse als bereit. Trendcharts bleiben ab 8 Punkten bereit. Chart-Titel, Kategorien, Farbschemata, Punktzahlen, Summary-Texte, Achsentitel, No-Data-Texte, Visualisierungssektionen, Settings-/Konfigurationslabels, Readiness-Hinweise, Fallback-Texte und Praesentationsnotizen werden ueber den SwiftPM-String-Katalog aus `Bundle.module` gelesen, damit Package-Ressourcen in App und Tests konsistent aufgeloest werden. Die Chart-Palette nutzt explizite Root-Farben fuer Blau, Gold, Orange, Olive und Pink, damit mobile Diagramme nicht versehentlich Rot/Gruen-Signale erzeugen. Die X-Achse begrenzt ihre gewuenschte Labeldichte auf kompakten iPhone-Breiten auf bis zu vier Labels, auf regulaeren Breiten auf bis zu acht Labels. Chart-Legenden und direkte Datenlabels zeigen auf kompakten Breiten ebenfalls bis zu vier Eintraege und fassen uebrige Legendenkategorien mit einem lokalisierten `weitere`-Hinweis zusammen. Statische Cleanup-Tests schuetzen die Visualisierungsdateien gegen Rueckfaelle zu direkten `String(localized:)`-Aufrufen, roten/gruenen Systemfarben sowie ungebremster Achsen-, Legenden- und Datenlabeldichte; `DataVisualizationView` haelt das Hoehenlabel zudem ausserhalb verschachtelter Text-Interpolation. Die Hinweise bleiben passiv: keine Echtzeit-Geraeteabfrage, kein Netzwerk-Sync, kein Sensorzugriff und keine Cloud-Analyse.

## Smartphone

Auf kompakten iPhone-Breiten zeigt `AegisAppView` eine reduzierte Tab-Leiste: Dashboard, Visualisierung, Chat, Werkzeuge und Settings. Alle weiteren Module bleiben im Werkzeuge-Hub erreichbar, darunter Import, Schnittstellen, Aria Core, Training, Suche, Aufgaben, Insights, Timeline, Journal und Website. Deep Links oder Navigationsereignisse zu auf dem Smartphone ausgeblendeten Tabs fallen kontrolliert auf den Werkzeuge-Hub zurueck, statt eine unsichtbare Tab-Auswahl zu setzen.

Die Smartphone-Implementierung ist lokal im SwiftUI-Code vorbereitet. Eine echte Installation auf einem physischen iPhone bleibt ein gesonderter Device-Gate: macOS, Xcode, Signing-Team, angeschlossenes entsperrtes iPhone und ein erfolgreicher Build/Run sind erforderlich.

## Training

Der Training-Tab enthaelt `Aria Node RPG`, ein kleines lokales 64-Knoten-RPG.
Es nutzt ein 8x8-Raster, Energie, Einsicht, Resonanz und Drift als Spielwerte.
Importierte Hostdaten koennen einen kleinen lokalen Trainingsbonus geben.
Das Spiel fuehrt kein echtes KI-Training, keine Hintergrundarbeit und keine Live-Synchronisierung aus.

## Chat

Der Chat-Tab enthaelt eine kleine lokale Frage-Struktur fuer Aria.
Nachrichten werden lokal im App-Speicher abgelegt und nicht synchronisiert.
Antworten sind einfache lokale Hilfskarten zu Status, Import, Training und Schutzgrenzen.
Neue Fragen koennen als `Frei`, `Status`, `Training`, `Import` oder `Schutz` eingeordnet werden.
Der Antwortton kann zwischen `Kurz`, `Ruhig`, `Werkbank` und `Chronik` gewechselt werden.
Offene Fragen erscheinen als lokale Circlebacks und koennen spaeter aufgegriffen oder als erledigt markiert werden.
Ein lokaler Frage-Puls zeigt Fragen, offene Circlebacks, erledigte Fragen und die Verteilung nach Fragetyp.
Es ist noch keine echte KI-, Cloud- oder Modellverbindung angeschlossen.
Der Verlauf kann ueber `Reset` im Chat wieder auf die Startnachricht zurueckgesetzt werden.

## Schutzgrenzen

- Kein Hintergrundpolling.
- Kein automatischer PC-, OBS-, NAS- oder Cloud-Zugriff.
- Kein Alert-Versand.
- Keine Remote-Scans.
- Keine Push-, E-Mail- oder Geraeteaktionen.
- Unbestaetigte Quellen werden als `UNKLAR` angezeigt.

## Datenquellen

Erlaubt sind nur:

- `manual`
- `local_file`
- `explicit_export`

Alles andere bleibt `UNKLAR`.

## Verwendung in Xcode

1. Neues iOS SwiftUI-Projekt erstellen.
2. Diesen Ordner als lokale Swift Package Dependency hinzufuegen.
3. `AegisMobileApp` oder `AegisAppView` als Einstieg verwenden.

Auf Windows wurde kein iOS-Build ausgefuehrt.
