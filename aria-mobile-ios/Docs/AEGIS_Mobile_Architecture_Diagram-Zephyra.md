# AEGIS Mobile Architekturdiagramm

Status: BioRender-artiger Blueprint als Mermaid-Diagramm.  
Grundsatz: manual import only.

```mermaid
flowchart LR
    subgraph collector["Collector Layer"]
        diag["Test-NetworkModuleAdvanced.ps1"]
        collectorRun["Start-DataCollector.ps1"]
    end

    subgraph storage["Storage Layer"]
        jsonl["diag_runs.jsonl"]
        baselineJson["baselines.json"]
        predictiveJson["predictive_alerts.jsonl"]
    end

    subgraph analytics["Analytics Layer"]
        baseline["Update-Baseline.ps1"]
        predictive["Update-PredictiveAlerts.ps1"]
    end

    subgraph exportLayer["Dashboard Export"]
        html["aegis_live_dashboard.html"]
        diagram["Mermaid / SVG / PDF Blueprint"]
    end

    subgraph ios["iOS Mobile Interface"]
        importTab["Import Tab"]
        interfaceTab["Schnittstellen Tab"]
        dashboardTab["Dashboard Tab"]
        settingsTab["Settings Tab"]
    end

    subgraph blocked["Not Active in v0.1"]
        remote["Remote scan"]
        obs["OBS control"]
        cloud["Cloud sync"]
        alerts["Push / E-Mail alerts"]
        scheduler["Scheduler"]
    end

    diag --> collectorRun
    collectorRun --> jsonl
    jsonl --> baseline
    jsonl --> predictive
    baseline --> baselineJson
    predictive --> predictiveJson
    jsonl --> html
    baselineJson --> html
    predictiveJson --> html
    jsonl -. "manual import only" .-> importTab
    baselineJson -. "manual import only" .-> importTab
    predictiveJson -. "manual import only" .-> importTab
    importTab --> dashboardTab
    interfaceTab --> settingsTab
    dashboardTab --> settingsTab

    remote -. blocked .-> ios
    obs -. blocked .-> ios
    cloud -. blocked .-> ios
    alerts -. blocked .-> ios
    scheduler -. blocked .-> ios

    classDef passive fill:#dff7e6,stroke:#14945b,stroke-width:2px,color:#0b3d20;
    classDef manual fill:#fff4cc,stroke:#b7791f,stroke-width:2px,color:#3b2a00;
    classDef blocked fill:#ffe0e0,stroke:#c53030,stroke-width:2px,stroke-dasharray: 5 5,color:#4a0000;

    class diag,collectorRun,jsonl,baselineJson,predictiveJson,baseline,predictive,html passive;
    class importTab,interfaceTab,dashboardTab,settingsTab,diagram manual;
    class remote,obs,cloud,alerts,scheduler blocked;
```

## Legende

- Gruen: lokale passive Daten und lokale Verarbeitung.
- Gelb: manuell bestaetigte Schnittstellen und Anzeige.
- Rot gestrichelt: ausdruecklich nicht aktivierte Automatik.

## iOS-Schnittstellenstatus

Der `Schnittstellen`-Tab ist ein lokales Protokollformular. Er scannt keine Ports, oeffnet keine USB-/Serial-/TCP-Verbindungen und setzt `MANUAL SYNC CONFIRMED` nur aus manuell gesetzten Pflichtfeldern abgeleitet.

## Aussagegrenze

Das Diagramm behauptet keine Live-Synchronisation, keine Autonomie, keine Echtzeitsteuerung und keine technische Uebersteuerung.
