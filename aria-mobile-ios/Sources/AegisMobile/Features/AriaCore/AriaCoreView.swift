import SwiftUI

public struct AriaCoreView: View {
    @Environment(AriaCoreStore.self) private var store

    @State private var interfaceSignal = ""
    @State private var autonomyQuery = ""
    @State private var hyperempathyQuery = ""
    @State private var interactionQuery = ""
    @State private var presenceQuery = ""
    @State private var showInterfaceDetail = false
    @State private var interfaceResult: SchnittstellenErgebnis?

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "core.section.interfaces")) {
                TextField(String(localized: "core.interface.placeholder"), text: $interfaceSignal)
                    .textInputAutocapitalization(.never)
                    .accessibilityLabel(String(localized: "core.interface.input.label"))

                Button(String(localized: "core.interface.classify")) {
                    interfaceResult = store.classifyInterfaceSignal(interfaceSignal)
                    showInterfaceDetail = true
                }
                .disabled(interfaceSignal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(String(localized: "core.interface.classify.label"))

                if let result = store.lastInterfaceAnalyse {
                    HStack {
                        StatTile(label: String(localized: "core.interface.events"), value: "\(result.ereignisse)")
                        StatTile(label: String(localized: "core.interface.confirmed"), value: "\(result.manuellBestaetigt)")
                        StatTile(label: String(localized: "core.interface.fault"), value: "\(result.faultHoldConnection)")
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(String(localized: "core.interface.analysis.label \(result.ereignisse) \(result.manuellBestaetigt) \(result.faultHoldConnection)"))
                }
            }

            Section(String(localized: "core.section.autonomy")) {
                TextField(String(localized: "core.autonomy.placeholder"), text: $autonomyQuery)
                    .textInputAutocapitalization(.never)
                    .accessibilityLabel(String(localized: "core.autonomy.input.label"))

                Button(String(localized: "core.autonomy.check")) {
                    _ = store.checkAutonomy(autonomyQuery)
                }
                .disabled(autonomyQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(String(localized: "core.autonomy.check.label"))

                if let result = store.lastAutonomyResult {
                    Label(result.entscheidung.label, systemImage: result.entscheidung == .blockieren ? "xmark.shield" : result.entscheidung == .umlenken ? "arrow.triangle.turn.up.right.diamond" : "checkmark.shield")
                        .foregroundStyle(result.entscheidung.color)
                        .accessibilityLabel(String(localized: "core.autonomy.result.label \(result.entscheidung.label)"))
                    Text(result.grund)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section(String(localized: "core.section.hyperempathy")) {
                TextField(String(localized: "core.hyperempathy.placeholder"), text: $hyperempathyQuery)
                    .textInputAutocapitalization(.never)
                    .accessibilityLabel(String(localized: "core.hyperempathy.input.label"))

                Button(String(localized: "core.hyperempathy.analyze")) {
                    _ = store.analyzeSignal(hyperempathyQuery)
                }
                .disabled(hyperempathyQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(String(localized: "core.hyperempathy.analyze.label"))

                if let result = store.lastHyperempathyResult {
                    Label(result.polaritaet.label, systemImage: "brain")
                        .foregroundStyle(result.polaritaet.color)
                        .accessibilityLabel("Polaritaet: \(result.polaritaet.label)")
                    Text(result.menschlichesSignal)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text("\(String(localized: "core.hyperempathy.nextstep"))\(result.naechsterSchritt)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section(String(localized: "core.section.interaction")) {
                TextField(String(localized: "core.interaction.placeholder"), text: $interactionQuery)
                    .textInputAutocapitalization(.never)
                    .accessibilityLabel(String(localized: "core.interaction.input.label"))

                Button(String(localized: "core.interaction.choose")) {
                    _ = store.chooseInteraction(interactionQuery)
                }
                .disabled(interactionQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(String(localized: "core.interaction.choose.label"))

                if let result = store.lastInteractionResult {
                    Label(result.modus.label, systemImage: "person.and.arrow.left.and.arrow.right")
                    .accessibilityLabel(String(localized: "core.interaction.modus.label \(result.modus.label)"))
                    Text(result.haltung)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section(String(localized: "core.section.presence")) {
                TextField(String(localized: "core.presence.placeholder"), text: $presenceQuery)
                    .textInputAutocapitalization(.never)
                    .accessibilityLabel(String(localized: "core.presence.input.label"))

                Button(String(localized: "core.presence.design")) {
                    _ = store.designPresence(presenceQuery)
                }
                .disabled(presenceQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(String(localized: "core.presence.design.label"))

                if let result = store.lastPresenceResult {
                    Label(result.ton.label, systemImage: "waveform")
                            .accessibilityLabel(String(localized: "core.presence.ton.label \(result.ton.label)"))
                    Text(result.aussehen)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section(String(localized: "core.section.resonance")) {
                Picker(String(localized: "core.resonance.level"), selection: Binding(
                    get: { store.selectedResonanzStufe },
                    set: { store.selectResonanceStufe($0) }
                )) {
                    ForEach(ResonanzStufeKey.allCases) { stufe in
                        Text(stufe.label).tag(stufe)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(String(localized: "core.resonance.level.label"))

                if let stufe = store.currentResonanceStufe {
                    Text(stufe.modul)
                        .font(.headline)
                    Text(stufe.gestalt)
                        .font(.subheadline)
                    Text(stufe.photonischePraesenz)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text(stufe.hyperempathieTiefe)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "core.resonance.safetyrules"))
                            .font(.caption.weight(.semibold))
                        ForEach(stufe.sicherheit, id: \.self) { regel in
                            Text("- \(regel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(stufe.modul), \(stufe.gestalt), \(stufe.sicherheit.joined(separator: ", "))")
                }
            }

            Section(String(localized: "core.section.safety")) {
                Text(String(localized: "core.safety.text"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(String(localized: "tab.ariacore"))
        .sheet(isPresented: $showInterfaceDetail) {
            if let result = interfaceResult {
                InterfaceResultSheet(result: result)
            }
        }
    }
}

private struct InterfaceResultSheet: View {
    let result: SchnittstellenErgebnis
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section(String(localized: "core.result.status")) {
                    Label(result.status.label, systemImage: "network")
                        .foregroundStyle(result.status.color)
                    Text(result.grund)
                        .font(.footnote)
                    Text(result.naechsterSchritt)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section(String(localized: "core.result.allowed")) {
                    ForEach(result.erlaubteAktionen, id: \.self) { aktion in
                        Label(aktion, systemImage: "checkmark.circle")
                            .foregroundStyle(.green)
                    }
                }

                Section(String(localized: "core.result.blocked")) {
                    ForEach(result.gesperrteAktionen, id: \.self) { aktion in
                        Label(aktion, systemImage: "xmark.circle")
                            .foregroundStyle(.red)
                    }
                }

                if !result.getroffeneRegeln.isEmpty {
                    Section(String(localized: "core.result.rules")) {
                        ForEach(result.getroffeneRegeln, id: \.self) { regel in
                            Text(regel)
                                .font(.caption.monospaced())
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "core.result.title"))
            .toolbar {
                Button(String(localized: "common.done")) { dismiss() }
            }
        }
    }
}
