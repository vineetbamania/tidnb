import AppIntents
import SwiftUI
import WidgetKit

private let tidnbAppGroupId = "group.com.tidnb.tidnb"
private let tidnbLogUrgeUrl = URL(string: "tidnb://log_urge?homeWidget")

// MARK: - Urge Counter Entry Model
struct UrgeCounterItem: Codable, Identifiable {
    let id: String
    let title: String
    var count: Int
}

// MARK: - Timeline Entry
struct TidnbWidgetEntry: TimelineEntry {
    let date: Date
    let freedomDays: String
    let savedAmount: String
    let vaultStatusLabel: String
    let vaultTitle: String
    let vaultCountdown: String
    let lockScreenSummary: String
    let urgeCounters: [UrgeCounterItem]
}

// MARK: - Timeline Provider
struct TidnbWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> TidnbWidgetEntry {
        TidnbWidgetEntry(
            date: Date(),
            freedomDays: "+7.8D",
            savedAmount: "₹42,500 SAVED",
            vaultStatusLabel: "2 LOCKED",
            vaultTitle: "Sony A7 IV Camera",
            vaultCountdown: "28D 14H LEFT",
            lockScreenSummary: "+7.8 Freedom Days Won • Next unlock in 28D",
            urgeCounters: [
                UrgeCounterItem(id: "sample_1", title: "Sony A7 IV Camera", count: 4),
                UrgeCounterItem(id: "sample_2", title: "Mechanical Watch", count: 1),
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TidnbWidgetEntry) -> Void) {
        completion(readEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TidnbWidgetEntry>) -> Void) {
        let entry = readEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func readEntry() -> TidnbWidgetEntry {
        let prefs = UserDefaults(suiteName: tidnbAppGroupId)
        var counters: [UrgeCounterItem] = []
        if let rawJson = prefs?.string(forKey: "active_urges_json"),
           let data = rawJson.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([UrgeCounterItem].self, from: data) {
            counters = decoded
        }

        return TidnbWidgetEntry(
            date: Date(),
            freedomDays: prefs?.string(forKey: "headline_freedom_days") ?? "+0.0D",
            savedAmount: prefs?.string(forKey: "headline_saved_amount") ?? "₹0 SAVED",
            vaultStatusLabel: prefs?.string(forKey: "vault_status_label") ?? "ALL CLEAR",
            vaultTitle: prefs?.string(forKey: "vault_title") ?? "VAULT CLEAR",
            vaultCountdown: prefs?.string(forKey: "vault_countdown") ?? "ALL CLEAR",
            lockScreenSummary: prefs?.string(forKey: "lock_screen_summary") ?? "+0.0 Freedom Days Won • Vault clear",
            urgeCounters: counters
        )
    }
}

// MARK: - Interactive Increment AppIntent (iOS 17+)
@available(iOS 17.0, *)
struct IncrementUrgeIntent: AppIntent {
    static var title: LocalizedStringResource = "Resisted Urge +1"
    static var description = IntentDescription("Increments resisted craving count for an active urge.")

    @Parameter(title: "Urge ID")
    var urgeId: String

    init() {}

    init(urgeId: String) {
        self.urgeId = urgeId
    }

    func perform() async throws -> some IntentResult {
        guard let prefs = UserDefaults(suiteName: tidnbAppGroupId) else {
            return .result()
        }

        if let rawJson = prefs.string(forKey: "active_urges_json"),
           let data = rawJson.data(using: .utf8),
           var items = try? JSONDecoder().decode([UrgeCounterItem].self, from: data) {
            for idx in items.indices where items[idx].id == urgeId {
                items[idx].count += 1
                break
            }
            if let encoded = try? JSONEncoder().encode(items),
               let jsonString = String(data: encoded, encoding: .utf8) {
                prefs.set(jsonString, forKey: "active_urges_json")
            }
        }

        var pending: [String] = []
        if let rawPending = prefs.string(forKey: "pending_widget_increments"),
           let data = rawPending.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            pending = decoded
        }
        pending.append("\(urgeId)::\(UUID().uuidString)")
        if let encodedPending = try? JSONEncoder().encode(pending),
           let pendingStr = String(data: encodedPending, encoding: .utf8) {
            prefs.set(pendingStr, forKey: "pending_widget_increments")
        }

        WidgetCenter.shared.reloadTimelines(ofKind: "TidnbUrgeCounterWidget")
        return .result()
    }
}

// MARK: - Container Background Compatibility
private extension View {
    @ViewBuilder
    func tidnbWidgetBackground() -> some View {
        let bgColor = Color(red: 0.04, green: 0.04, blue: 0.04)
        if #available(iOS 17.0, *) {
            self.containerBackground(bgColor, for: .widget)
        } else {
            self
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .background(bgColor)
        }
    }
}

// MARK: - 1. Compact Counters Widget View
struct TidnbSmallWidgetView: View {
    let entry: TidnbWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.freedomDays)
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
                .lineLimit(1)
            Text(entry.savedAmount)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(12)
        .tidnbWidgetBackground()
    }
}

// MARK: - 2. Compact Status Strip View
struct TidnbMediumWidgetView: View {
    let entry: TidnbWidgetEntry

    var isLocked: Bool {
        entry.vaultTitle != "VAULT CLEAR" && entry.vaultCountdown != "ALL CLEAR"
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(isLocked ? "● \(entry.vaultStatusLabel) • \(entry.vaultCountdown)" : "● ALL CLEAR")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(isLocked ? Color(red: 1.0, green: 0.7, blue: 0.0) : Color(red: 0.8, green: 1.0, blue: 0.0))
                    .lineLimit(1)
                Text(isLocked ? entry.vaultTitle : "No active cooling vaults")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            Spacer()
            if let logUrl = tidnbLogUrgeUrl {
                Link(destination: logUrl) {
                    Text("+ LOG")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(white: 0.12))
                        .cornerRadius(4)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(14)
        .tidnbWidgetBackground()
    }
}

// MARK: - 3. Urge Counters Widget View
struct TidnbUrgeCounterWidgetView: View {
    let entry: TidnbWidgetEntry
    @Environment(\.widgetFamily) var family

    private var maxRows: Int {
        switch family {
        case .systemSmall: return 3
        case .systemMedium: return 3
        case .systemLarge: return 8
        default: return 3
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("URGE COUNTERS")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.gray)
                Spacer()
                if let logUrl = tidnbLogUrgeUrl {
                    Link(destination: logUrl) {
                        Text("+ LOG")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color(white: 0.12))
                            .cornerRadius(4)
                    }
                }
            }

            if entry.urgeCounters.isEmpty {
                Spacer()
                Text("No active urges")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                ForEach(entry.urgeCounters.prefix(maxRows)) { item in
                    HStack(spacing: 8) {
                        Text(item.title)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Spacer()
                        Text("\(item.count)x")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(red: 1.0, green: 0.7, blue: 0.0))
                        if #available(iOS 17.0, *) {
                            Button(intent: IncrementUrgeIntent(urgeId: item.id)) {
                                Text("+")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
                                    .frame(width: 28, height: 22)
                                    .background(Color(white: 0.14))
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(12)
        .tidnbWidgetBackground()
    }
}

// MARK: - Widget Definitions
struct TidnbSmallWidget: Widget {
    let kind = "TidnbSmallWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TidnbWidgetProvider()) { entry in
            TidnbSmallWidgetView(entry: entry)
        }
        .configurationDisplayName("TIDNB Counters")
        .description("Freedom Days won and monthly savings counter.")
        .supportedFamilies([.systemSmall])
    }
}

struct TidnbMediumWidget: Widget {
    let kind = "TidnbMediumWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TidnbWidgetProvider()) { entry in
            TidnbMediumWidgetView(entry: entry)
        }
        .configurationDisplayName("TIDNB Status")
        .description("Compact cooling vault status strip with + LOG shortcut.")
        .supportedFamilies([.systemMedium])
    }
}

struct TidnbUrgeCounterWidget: Widget {
    let kind = "TidnbUrgeCounterWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TidnbWidgetProvider()) { entry in
            TidnbUrgeCounterWidgetView(entry: entry)
        }
        .configurationDisplayName("TIDNB Urge Counters")
        .description("Tap + whenever you resist an urge again.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct TidnbWidgetBundle: WidgetBundle {
    var body: some Widget {
        TidnbSmallWidget()
        TidnbMediumWidget()
        TidnbUrgeCounterWidget()
    }
}
