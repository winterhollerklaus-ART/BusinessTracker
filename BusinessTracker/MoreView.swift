import SwiftUI
import SwiftData

struct MoreView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \BusinessEvent.date, order: .reverse) var events: [BusinessEvent]
    @Query var settingsList: [AppSettings]
    
    var settings: AppSettings? {
        settingsList.first
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section("Business Timeline") {
                    NavigationLink {
                        TimelineView(events: events)
                    } label: {
                        Label("Timeline", systemImage: "clock.arrow.circlepath")
                    }
                }
                
                Section("Settings") {
                    NavigationLink {
                        SettingsDetailView()
                    } label: {
                        Label("Business Settings", systemImage: "gearshape.fill")
                    }
                }
                
                Section("Info") {
                    Text("Solo Business Commander")
                    Text("Version 0.1 MVP")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("More")
            .onAppear {
                ensureSettingsExists()
            }
        }
    }
    
    private func ensureSettingsExists() {
        if settingsList.isEmpty {
            let s = AppSettings()
            context.insert(s)
            try? context.save()
        }
    }
}

// MARK: - Timeline

struct TimelineView: View {
    let events: [BusinessEvent]
    
    var body: some View {
        List {
            if events.isEmpty {
                Text("Noch keine Ereignisse erfasst.")
                    .foregroundColor(.secondary)
            } else {
                ForEach(events) { event in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.headline)
                        if let detail = event.detail {
                            Text(detail)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Text(event.date, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Timeline")
    }
}

// MARK: - Settings Detail

struct SettingsDetailView: View {
    @Environment(\.modelContext) private var context
    @Query var settingsList: [AppSettings]
    
    var body: some View {
        Form {
            if let settings = settingsList.first {
                Section("Business") {
                    TextField("Business name",
                              text: Binding(
                                get: { settings.businessName ?? "" },
                                set: { settings.businessName = $0.isEmpty ? nil : $0 }
                              ))
                    TextField("Steuernummer",
                              text: Binding(
                                get: { settings.taxNumber ?? "" },
                                set: { settings.taxNumber = $0.isEmpty ? nil : $0 }
                              ))
                }
                
                Section("General") {
                    TextField("Currency code", text: Binding(
                        get: { settings.currencyCode },
                        set: { settings.currencyCode = $0 }
                    ))
                    Stepper("Start year: \(settings.startYear)", value: Binding(
                        get: { settings.startYear },
                        set: { settings.startYear = $0 }
                    ), in: 1900...2100)
                }
            } else {
                Text("Settings object konnte nicht geladen werden.")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Settings")
        .onDisappear {
            try? context.save()
        }
    }
}
